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
struct D{const char*n;float x,y,z,yaw;}ds[]={{"gran",-92,150,118,70},{"bea",-98,208,-36,325},{"hob",-108,181,72,60},{"nell",-201,181,62,130},{"sten",-229,152,94,135},{"ada",-150,243,49,90},{"pasco",-150,275,20,90}};
for(auto&d:ds){float t=d.yaw*M_PI/180,fx=sin(t),fz=-cos(t),rx=-fz,rz=fx;printf("%s\n",d.n);
for(int m=0;m<3;m++){float worst=1e9;string w="nothing";int wide=m==0?12:m==1?25:12,len=m==0?150:m==1?110:100;for(int i=2;i<=len;i+=4)for(int j=-wide;j<=wide;j+=3){float s=m==2?1:-1,x=d.x+fx*(20+i)*s+rx*j,z=d.z+fz*(20+i)*s+rz*j;for(auto&q:col(x,z)){float line=d.y+(m==1?i*0.2:0);float free=line-q.first;if(free<worst){worst=free;char b[99];sprintf(b,"%s at %d m, %d m aside",q.second?"house or deck":"rock",i,j);w=b;}}}
printf("   %s: least free height under the line %.1f m, %s\n",m==0?"level, 150 m before, 12 m aside":m==1?"slope 1 in 5, 110 m before, 25 m aside":"level, 100 m behind, 12 m aside",worst,w.c_str());}
float g=1e9;for(int i=-20;i<=20;i+=4)for(int j=-16;j<=0;j+=1)for(auto&q:col(d.x+fx*i+rx*j,d.z+fz*i+rz*j))if(!q.second)g=min(g,(float)fabs(d.y-q.first)+max(0,-12-j));printf("   terrace meets the deck: %.1f m off\n",g);
float top=-1e9;for(int i=-20;i<=20;i+=4)for(int j=-12;j<=12;j+=2)for(auto&q:col(d.x+fx*i+rx*j,d.z+fz*i+rz*j))if(!q.second)top=max(top,q.first-d.y);printf("   highest rock over the deck itself %.1f m\n",top);}}
