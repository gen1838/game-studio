#include <cstdio>
#include <cmath>
#include <vector>
#include <string>
#include <algorithm>
#include <cstring>
using namespace std;struct V{float x,y,z;};vector<V>T;vector<int>kind;
void rd(string p,V o,int k){FILE*f=fopen(p.c_str(),"rb");fseek(f,0,2);long n=ftell(f);rewind(f);vector<V>v(n/12);fread(v.data(),12,v.size(),f);fclose(f);for(auto&a:v)T.push_back({a.x+o.x,a.y+o.y,a.z+o.z});for(size_t i=0;i<v.size()/3;i++)kind.push_back(k);}
// heights of all surfaces over x,z
vector<pair<float,int>> col(float x,float z){vector<pair<float,int>>h;for(size_t i=0;i<T.size();i+=3){V a=T[i],b=T[i+1],c=T[i+2];if(min(a.x,min(b.x,c.x))>x||max(a.x,max(b.x,c.x))<x||min(a.z,min(b.z,c.z))>z||max(a.z,max(b.z,c.z))<z)continue;float d=(b.z-c.z)*(a.x-c.x)+(c.x-b.x)*(a.z-c.z);if(fabs(d)<1e-6)continue;float u=((b.z-c.z)*(x-c.x)+(c.x-b.x)*(z-c.z))/d,v=((c.z-a.z)*(x-c.x)+(a.x-c.x)*(z-c.z))/d;if(u<0||v<0||u+v>1)continue;h.push_back({u*a.y+v*b.y+(1-u-v)*c.y,kind[i/3]});}sort(h.begin(),h.end());return h;}
int main(){rd("doorstep.land",{-135,148,0},0);rd("doorstep.solids",{-135,148,0},1);rd("doorstep_low.land",{-150,98,120},0);rd("doorstep_low.solids",{-150,98,120},1);
struct D{const char*n;float x,y,z,yaw;}ds[]={{"Gran",-88,150,129,70},{"Bea",-88,208,-43,325},{"Hob",-104,181,79,60},{"Nell",-204,196,65,130},{"Sten",-232,152,97,135},{"Ada",-150,243,57,90},{"Pasco",-150,280,28,90}};
for(auto&d:ds){float t=d.yaw*M_PI/180,fx=sin(t),fz=-cos(t),rx=-fz,rz=fx;float hi=-1e9,lo=1e9;int out=0,n=0,above=0;for(int i=-20;i<=20;i+=4)for(int j=-12;j<=12;j+=4){auto h=col(d.x+fx*i+rx*j,d.z+fz*i+rz*j);n++;float g=-1e9;for(auto&q:h)if(q.second==0)g=max(g,q.first);if(g<-1e8){out++;continue;}hi=max(hi,g);lo=min(lo,g);if(g>d.y)above++;}
printf("%s deck y%.0f: rock under it %.0f..%.0f, over open air %d%%, rock above the deck %d%%\n",d.n,d.y,lo,hi,out*100/n,above*100/n);
for(int s=-1;s<=1;s+=2){float worst=-1e9;string w;for(int i=20;i<=(s<0?170:120);i+=5)for(int j=-12;j<=12;j+=6){float x=d.x+fx*i*s+rx*j,z=d.z+fz*i*s+rz*j;for(auto&q:col(x,z)){float o=q.first-d.y;if(o>worst){worst=o;char b[99];sprintf(b,"%s %.0f m %s at %d m, %d m aside",q.second?"built":"rock",o,s<0?"before":"behind",i,j);w=b;}}}printf("    highest %s\n",w.c_str());}}
puts("CRACK");float P[][4]={{-250,245,45,0},{-215,215,0,28},{-190,180,-35,24},{-160,150,-62,20},{-150,122,-118,26},{-140,125,-170,0}};for(int k=0;k<5;k++)for(int s=0;s<4;s++){float f=s/4.0,x=P[k][0]+(P[k+1][0]-P[k][0])*f,y=P[k][1]+(P[k+1][1]-P[k][1])*f,z=P[k][2]+(P[k+1][2]-P[k][2])*f;printf("%4.0f %4.0f %4.0f:",x,y,z);for(auto&q:col(x,z))printf(" %.0f%s",q.first,q.second?"b":"");puts("");}
puts("LEDGE");for(int x=-225;x<=-205;x+=5){for(int z=-72;z<=-52;z+=5){printf("[");for(auto&q:col(x,z))printf("%.0f ",q.first);printf("] ");}puts("");}}
