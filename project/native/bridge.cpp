#define WIN32_LEAN_AND_MEAN
#define NOMINMAX
#include <windows.h>
#include <winsock2.h>
#include <ws2tcpip.h>
#include <objidl.h>
#include <gdiplus.h>
#include <string>
#include <vector>
#include <fstream>
#include <sstream>
#include <iostream>
#include <algorithm>
#include <cstring>
#include <cstddef>
#include <cctype>
#include <memory>
#include <mutex>
#include <thread>
#include <atomic>
#include "Processing.NDI.Lib.h"
#pragma comment(lib, "ws2_32.lib")
#pragma comment(lib, "gdiplus.lib")
#pragma comment(lib, "ole32.lib")
#pragma comment(lib, "Processing.NDI.Lib.x64.lib")
using namespace Gdiplus;
static NDIlib_send_instance_t g_sender = nullptr;
static std::mutex g_sendMutex;
static std::atomic<bool> g_running{true};
static ULONG_PTR g_gdiplusToken = 0;

static std::string lower(std::string s){ std::transform(s.begin(),s.end(),s.begin(),[](unsigned char c){return (char)std::tolower(c);}); return s; }
static void reply(SOCKET s, int code, const char* status, const std::string& body, const char* type="application/json"){
    std::ostringstream h; h << "HTTP/1.1 " << code << " " << status << "\r\nContent-Type: " << type << "\r\nContent-Length: " << body.size() << "\r\nConnection: close\r\nAccess-Control-Allow-Origin: *\r\nAccess-Control-Allow-Methods: GET, POST, OPTIONS\r\nAccess-Control-Allow-Headers: Content-Type\r\nCache-Control: no-store\r\n\r\n";
    auto hs=h.str(); send(s,hs.c_str(),(int)hs.size(),0); if(!body.empty())send(s,body.data(),(int)body.size(),0);
}
static bool startNdi(const std::string& name, std::string& message){
    std::lock_guard<std::mutex> lock(g_sendMutex);
    if(g_sender){ message="NDI sender is already running"; return true; }
    if(!NDIlib_initialize()){ message="NDIlib_initialize failed. Check NDI 6 runtime installation and licence."; return false; }
    NDIlib_send_create_t desc{}; desc.p_ndi_name=name.empty()?"CHURCHFLOW COUNTDOWN":name.c_str(); desc.clock_video=true; desc.clock_audio=false;
    g_sender=NDIlib_send_create(&desc);
    if(!g_sender){ NDIlib_destroy(); message="NDIlib_send_create failed. Check NDI runtime and network permissions."; return false; }
    message="NDI source started: CHURCHFLOW COUNTDOWN"; return true;
}
static void stopNdi(){
    std::lock_guard<std::mutex> lock(g_sendMutex);
    if(g_sender){ NDIlib_send_destroy(g_sender); g_sender=nullptr; NDIlib_destroy(); }
}
static bool sendImage(const char* bytes, size_t length, std::string& err){
    std::unique_lock<std::mutex> lock(g_sendMutex, std::try_to_lock);
    if(!lock.owns_lock()){err="Frame skipped: sender is busy";return false;}
    if(!g_sender){err="NDI sender is not started";return false;}
    HGLOBAL mem=GlobalAlloc(GMEM_MOVEABLE,length); if(!mem){err="Out of memory";return false;}
    void* ptr=GlobalLock(mem); memcpy(ptr,bytes,length); GlobalUnlock(mem);
    IStream* stream=nullptr; if(CreateStreamOnHGlobal(mem,TRUE,&stream)!=S_OK){GlobalFree(mem);err="Could not create image stream";return false;}
    Bitmap bmp(stream); if(bmp.GetLastStatus()!=Ok){stream->Release();err="Invalid PNG frame";return false;}
    UINT w=bmp.GetWidth(), h=bmp.GetHeight(); if(!w||!h||w>3840||h>2160){stream->Release();err="Unsupported frame dimensions";return false;}
    Rect r(0,0,(INT)w,(INT)h); BitmapData bd{}; if(bmp.LockBits(&r,ImageLockModeRead,PixelFormat32bppARGB,&bd)!=Ok){stream->Release();err="Could not decode frame";return false;}
    std::vector<unsigned char> pixels((size_t)w*h*4);
    for(UINT y=0;y<h;y++) memcpy(pixels.data()+(size_t)y*w*4,(const unsigned char*)bd.Scan0+(ptrdiff_t)y*bd.Stride,(size_t)w*4);
    bmp.UnlockBits(&bd); stream->Release();
    NDIlib_video_frame_v2_t f{}; f.xres=(int)w; f.yres=(int)h; f.FourCC=NDIlib_FourCC_type_BGRA; f.frame_rate_N=15; f.frame_rate_D=1; f.picture_aspect_ratio=(float)w/(float)h; f.frame_format_type=NDIlib_frame_format_type_progressive; f.timecode=0; f.p_data=pixels.data(); f.line_stride_in_bytes=(int)w*4;
    NDIlib_send_send_video_v2(g_sender,&f); return true;
}
static std::string readIndex(){ std::ifstream f("web/index.html",std::ios::binary); if(!f)return "ChurchFlow web/index.html missing. Start the bridge from its project folder."; std::ostringstream ss;ss<<f.rdbuf();return ss.str(); }
static void handle(SOCKET s){
    std::string req; char buf[8192]; size_t headEnd=std::string::npos;
    while((headEnd=req.find("\r\n\r\n"))==std::string::npos && req.size()<65536){int n=recv(s,buf,sizeof(buf),0);if(n<=0){closesocket(s);return;}req.append(buf,n);}
    if(headEnd==std::string::npos){reply(s,400,"Bad Request","{\"ok\":false}");closesocket(s);return;}
    std::string header=req.substr(0,headEnd+4), body=req.substr(headEnd+4); std::istringstream hs(header);std::string method,path,version;hs>>method>>path>>version; auto q=path.find('?'); if(q!=std::string::npos)path=path.substr(0,q);
    size_t contentLen=0; std::string line; while(std::getline(hs,line)){auto p=lower(line).find("content-length:");if(p!=std::string::npos){try{contentLen=(size_t)std::stoul(line.substr(p+15));}catch(...){}}}
    while(body.size()<contentLen){int n=recv(s,buf,(int)std::min(sizeof(buf),contentLen-body.size()),0);if(n<=0)break;body.append(buf,n);} 
    if(method=="OPTIONS"){reply(s,204,"No Content","");}
    else if(method=="GET"&&path=="/health"){bool active=false;{std::lock_guard<std::mutex>l(g_sendMutex);active=g_sender!=nullptr;}reply(s,200,"OK",std::string("{\"ok\":true,\"ndi\":")+(active?"true":"false")+",\"active\":"+(active?"true":"false")+"}");}
    else if(method=="POST"&&path=="/start"){std::string msg;bool ok=startNdi("CHURCHFLOW COUNTDOWN",msg);reply(s,ok?200:500,ok?"OK":"Internal Server Error",std::string("{\"ok\":")+(ok?"true":"false")+",\"message\":\""+msg+"\"}");}
    else if(method=="POST"&&path=="/stop"){stopNdi();reply(s,200,"OK","{\"ok\":true,\"message\":\"NDI sender stopped\"}");}
    else if(method=="POST"&&path=="/frame"){std::string err;bool ok=sendImage(body.data(),body.size(),err);reply(s,ok?200:409,ok?"OK":"Conflict",std::string("{\"ok\":")+(ok?"true":"false")+",\"message\":\""+(ok?"frame sent":err)+"\"}");}
    else if(method=="GET"&&(path=="/"||path=="/index.html")){reply(s,200,"OK",readIndex(),"text/html; charset=utf-8");}
    else reply(s,404,"Not Found","{\"ok\":false,\"message\":\"not found\"}");
    closesocket(s);
}
int main(){
    GdiplusStartupInput gd; if(GdiplusStartup(&g_gdiplusToken,&gd,nullptr)!=Ok){std::cerr<<"GDI+ startup failed\n";return 1;}
    WSADATA wd{}; if(WSAStartup(MAKEWORD(2,2),&wd)!=0){std::cerr<<"Winsock startup failed\n";return 1;}
    SOCKET server=socket(AF_INET,SOCK_STREAM,IPPROTO_TCP); if(server==INVALID_SOCKET)return 2;
    sockaddr_in addr{};addr.sin_family=AF_INET;addr.sin_port=htons(47831);addr.sin_addr.s_addr=htonl(INADDR_LOOPBACK);
    if(bind(server,(sockaddr*)&addr,sizeof(addr))==SOCKET_ERROR){std::cerr<<"Port 47831 unavailable\n";return 3;} listen(server,8);
    std::cout<<"ChurchFlow local bridge: http://127.0.0.1:47831/\n";
    while(g_running){SOCKET c=accept(server,nullptr,nullptr);if(c==INVALID_SOCKET)break;std::thread([c](){handle(c);}).detach();}
    stopNdi();closesocket(server);WSACleanup();GdiplusShutdown(g_gdiplusToken);return 0;
}
