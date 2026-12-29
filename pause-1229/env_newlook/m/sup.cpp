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
for(auto&d:ds){float t=d.yaw*M_PI/180,fx=sin(t),fz=-cos(t),rx=-fz,rz=fx;printf("%s y%.0f; terrace within 6 m of its height, metres along the way in (- before, + behind) and aside:\n",d.n,d.y);for(int j=-32;j<=32;j+=8){printf(" %4d:",j);for(int i=-40;i<=40;i+=8){auto h=col(d.x+fx*i+rx*j,d.z+fz*i+rz*j);float g=-999;for(auto&q:h)if(q.second==0)g=max(g,q.first);if(g<-900)printf("   .");else printf("%4.0f",g-d.y);}puts("");}}}

