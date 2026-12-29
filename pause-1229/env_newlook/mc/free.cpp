#include <cstdio>
#include <cmath>
#include <vector>
#include <string>
#include <algorithm>
using namespace std;struct V{float x,y,z;};V operator-(V a,V b){return{a.x-b.x,a.y-b.y,a.z-b.z};}V operator+(V a,V b){return{a.x+b.x,a.y+b.y,a.z+b.z};}V operator*(V a,float k){return{a.x*k,a.y*k,a.z*k};}float dot(V a,V b){return a.x*b.x+a.y*b.y+a.z*b.z;}V X(V a,V b){return{a.y*b.z-a.z*b.y,a.z*b.x-a.x*b.z,a.x*b.y-a.y*b.x};}
vector<V>T;void rd(string p){FILE*f=fopen(p.c_str(),"rb");fseek(f,0,2);long n=ftell(f);rewind(f);vector<V>v(n/12);fread(v.data(),12,v.size(),f);fclose(f);for(auto a:v)T.push_back(a+V{-135,148,0});}
float ray(V o,V d){float best=200;for(size_t i=0;i<T.size();i+=3){V a=T[i],e=T[i+1]-a,g=T[i+2]-a,p=X(d,g);float q=dot(e,p);if(fabs(q)<1e-9)continue;V s=o-a;float u=dot(s,p)/q;if(u<0||u>1)continue;V k=X(s,e);float v=dot(d,k)/q;if(v<0||u+v>1)continue;float t=dot(g,k)/q;if(t>0&&t<best)best=t;}return best;}
int main(){for(string f:{"doorstep.land","doorstep.solids","doorstep.newthings"})rd(f);V P[]={{-250,229,45},{-215,199,0},{-190,164,-35},{-160,134,-62},{-150,108,-118},{-140,109,-170}};
for(int s=0;s<5;s++)for(int k=0;k<5;k++){V a=P[s],d=P[s+1]-a,o=a+d*(k/5.f);float L=sqrt(dot(d,d));d=d*(1/L);V r=X(d,V{0,1,0});r=r*(1/sqrt(dot(r,r)));V u=X(r,d);float w=1e9;for(int i=0;i<24;i++){float t=i*M_PI/12;w=min(w,ray(o,r*cosf(t)+u*sinf(t)));}
printf("(%.0f,%.0f,%.0f) left %.0f right %.0f up %.0f down %.0f nearest %.1f\n",o.x,o.y,o.z,ray(o,r*-1),ray(o,r),ray(o,u),ray(o,u*-1),w);}}
