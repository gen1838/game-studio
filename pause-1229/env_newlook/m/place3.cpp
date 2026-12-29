#include <cstdio>
#include <cmath>
#include <vector>
#include <string>
#include <algorithm>
#include <cstring>
using namespace std;struct V{float x,y,z;};vector<V>T;vector<int>kind;
void rd(string p,V o,int k){FILE*f=fopen(p.c_str(),"rb");fseek(f,0,2);long n=ftell(f);rewind(f);vector<V>v(n/12);fread(v.data(),12,v.size(),f);fclose(f);float P[7][3]={{-92,150,118},{-98,208,-36},{-108,181,72},{-201,181,62},{-229,152,94},{-150,243,49},{-150,275,20}};int st=k?36:3;for(size_t i=0;i+st<=v.size();i+=st){V m{0,0,0};for(int q=0;q<st;q++){m.x+=v[i+q].x/st;m.y+=v[i+q].y/st;m.z+=v[i+q].z/st;}bool skip=false;if(k)for(auto&p:P)if(fabs(m.x+o.x-p[0])+fabs(m.y+o.y-p[1]+1)+fabs(m.z+o.z-p[2])<2)skip=true;if(skip)continue;for(int q=0;q<st;q++)T.push_back({v[i+q].x+o.x,v[i+q].y+o.y,v[i+q].z+o.z});for(int q=0;q<st/3;q++)kind.push_back(k);}}
// heights of all surfaces over x,z
vector<pair<float,int>> col(float x,float z){vector<pair<float,int>>h;for(size_t i=0;i<T.size();i+=3){V a=T[i],b=T[i+1],c=T[i+2];if(min(a.x,min(b.x,c.x))>x||max(a.x,max(b.x,c.x))<x||min(a.z,min(b.z,c.z))>z||max(a.z,max(b.z,c.z))<z)continue;float d=(b.z-c.z)*(a.x-c.x)+(c.x-b.x)*(a.z-c.z);if(fabs(d)<1e-6)continue;float u=((b.z-c.z)*(x-c.x)+(c.x-b.x)*(z-c.z))/d,v=((c.z-a.z)*(x-c.x)+(a.x-c.x)*(z-c.z))/d;if(u<0||v<0||u+v>1)continue;h.push_back({u*a.y+v*b.y+(1-u-v)*c.y,kind[i/3]});}sort(h.begin(),h.end());return h;}
int main(int c0,char**v){rd("doorstep.land",{-135,148,0},0);rd("doorstep.solids",{-135,148,0},1);rd("doorstep_low.land",{-150,98,120},0);rd("doorstep_low.solids",{-150,98,120},1);

float hx=atof(v[1]),hy=atof(v[2]),hz=atof(v[3]),fx0=atof(v[4]),fy0=atof(v[5]),fz0=atof(v[6]);
struct D{const char*n;float x,y,z,yaw;}ds[]={{"gran",-101.650768,150,121.144950,70},{"bea",-94.855050,210,-16.349232,340},{"hob",-102.232233,179,70.232233,45},{"nell",-197.084889,181,61.606969,130},{"sten",-231.232233,150,85.767767,135},{"ada",-118.232233,241,35.232233,45},{"pasco",-147.500000,273,4.000000,90}};
struct R{float cost;string s;};
// height grids of rock and boxes, 2 m
static float G[160][160];auto cell=[&](float a,float o){int i=(int)floor((a-o)/2);return i;};
const float OX=-295,OZ=-160;for(int a=0;a<160;a++)for(int b=0;b<160;b++){G[a][b]=-1e9;for(auto&q:col(OX+a*2+1,OZ+b*2+1))G[a][b]=max(G[a][b],q.first);}
auto g=[&](float x,float z){int a=cell(x,OX),b=cell(z,OZ);return a<0||b<0||a>159||b>159?-1e9f:G[a][b];};
for(auto&d:ds){vector<R>all;for(float dx=-8;dx<=8;dx+=1)for(float dz=-8;dz<=8;dz+=1)for(float dy=-2;dy<=2;dy+=1)for(int yaw=d.yaw-10;yaw<=d.yaw+10;yaw+=5){float X=d.x+dx,Y=d.y+dy,Z=d.z+dz,t=yaw*M_PI/180,fx=sin(t),fz=-cos(t),rx=-fz,rz=fx;bool ok=true;
 for(int k=0;k<=60&&ok;k++){float u=k/60.f,cx=fx0+(hx-fx0)*u,cy=fy0+(hy+7-fy0)*u,cz=fz0+(hz-fz0)*u;float a=(cx-X)*fx+(cz-Z)*fz,b=(cx-X)*rx+(cz-Z)*rz;if(fabs(a)<23.5&&fabs(b)<12)ok=false; if(fabs(a)<70&&fabs(b)<10&&cy>Y-1&&cy<Y+14)ok=false;}
 {float a=(hx-X)*fx+(hz-Z)*fz,b=(hx-X)*rx+(hz-Z)*rz;if(fabs(a)<28&&fabs(b)<15)ok=false;}
 if(!ok)continue;float near=1e9;int all_=0,on=0;for(int i=-19;i<=19&&ok;i+=2)for(int j=-20;j<=20;j+=2){float h=g(X+fx*i+rx*j,Z+fz*i+rz*j);if(abs(j)<=8){all_++;if(h>Y-0.4){ok=false;break;}if(h>Y-7)on++;}if(h>Y-3&&h<Y+1)near=min(near,(float)max(0,abs(j)-8));}float sup=all_?on/(float)all_:0;
 if(!ok||near>11)continue;
 for(int i=23;i<=170&&ok;i+=4)for(int j=-10;j<=10;j+=4){if(g(X-fx*i+rx*j,Z-fz*i+rz*j)>Y-3||(i<=120&&g(X+fx*i+rx*j,Z+fz*i+rz*j)>Y-3)){ok=false;break;}}
 for(int i=23;i<=130&&ok;i+=4)for(int j=-25;j<=25;j+=5)if(g(X-fx*i+rx*j,Z-fz*i+rz*j)>Y+(i-20)*0.2f+(abs(j)>14?3:0)){ok=false;break;}
 if(!ok)continue;float c=near*5+(1-sup)*70+1.5*sqrt(dx*dx+dz*dz)+2*fabs(dy)+abs(yaw-d.yaw)*0.4;char b[120];sprintf(b,"%s (%.0f, %.0f, %.0f) yaw %d, terrace %.0f m away, rock under %.0f%%",d.n,X,Y,Z,yaw,near,sup*100);all.push_back({c,b});}
 sort(all.begin(),all.end(),[](const R&a,const R&b){return a.cost<b.cost;});printf("%s: %zu places\n",d.n,all.size());for(size_t i=0;i<all.size()&&i<2;i++)printf("  %.0f %s\n",all[i].cost,all[i].s.c_str());}
}