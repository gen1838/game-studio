// near <samples.faces> <step> <targets...>: distance from points on the first mesh to the nearest point of the others
#include <cstdio>
#include <cmath>
#include <vector>
#include <unordered_map>
#include <algorithm>
using namespace std; struct V{float x,y,z;}; V operator-(V a,V b){return{a.x-b.x,a.y-b.y,a.z-b.z};} V operator+(V a,V b){return{a.x+b.x,a.y+b.y,a.z+b.z};} V operator*(V a,float s){return{a.x*s,a.y*s,a.z*s};} float dot(V a,V b){return a.x*b.x+a.y*b.y+a.z*b.z;}
vector<V> rd(const char*p){FILE*f=fopen(p,"rb");fseek(f,0,2);long n=ftell(f);rewind(f);vector<V>v(n/12);fread(v.data(),12,v.size(),f);fclose(f);return v;}
V cp(V p,V a,V b,V c){V ab=b-a,ac=c-a,ap=p-a;float d1=dot(ab,ap),d2=dot(ac,ap);if(d1<=0&&d2<=0)return a;V bp=p-b;float d3=dot(ab,bp),d4=dot(ac,bp);if(d3>=0&&d4<=d3)return b;float vc=d1*d4-d3*d2;if(vc<=0&&d1>=0&&d3<=0)return a+ab*(d1/(d1-d3));V q=p-c;float d5=dot(ab,q),d6=dot(ac,q);if(d6>=0&&d5<=d6)return c;float vb=d5*d2-d1*d6;if(vb<=0&&d2>=0&&d6<=0)return a+ac*(d2/(d2-d6));float va=d3*d6-d5*d4;if(va<=0&&d4-d3>=0&&d5-d6>=0)return b+(c-b)*((d4-d3)/((d4-d3)+(d5-d6)));float s=1/(va+vb+vc);return a+ab*(vb*s)+ac*(vc*s);}
int main(int n,char**v){auto A=rd(v[1]);float st=atof(v[2]);vector<V>T;for(int i=3;i<n;i++){auto t=rd(v[i]);T.insert(T.end(),t.begin(),t.end());}
const float C=3;auto k=[](int x,int y,int z){return ((long)(x+2000)<<40)|((long)(y+2000)<<20)|(z+2000);};unordered_map<long,vector<int>>g;
for(int i=0;i<(int)T.size();i+=3){V a=T[i],b=T[i+1],c=T[i+2];auto lo=[&](float x,float y,float z){return(int)floor(min(x,min(y,z))/C);};auto hi=[&](float x,float y,float z){return(int)floor(max(x,max(y,z))/C);};for(int x=lo(a.x,b.x,c.x);x<=hi(a.x,b.x,c.x);x++)for(int y=lo(a.y,b.y,c.y);y<=hi(a.y,b.y,c.y);y++)for(int z=lo(a.z,b.z,c.z);z<=hi(a.z,b.z,c.z);z++)g[k(x,y,z)].push_back(i);}
struct R{float d;V p;};vector<R>r;
for(size_t i=0;i<A.size();i+=3){V a=A[i],b=A[i+1],c=A[i+2];float m=sqrt(max(dot(b-a,b-a),max(dot(c-a,c-a),dot(c-b,c-b))));int q=max(1,(int)ceil(m/st));for(int s=0;s<=q;s++)for(int t=0;t+s<=q;t++){V p=a+(b-a)*(float(s)/q)+(c-a)*(float(t)/q);float best=1e9;int X=floor(p.x/C),Y=floor(p.y/C),Z=floor(p.z/C);for(int R=0;R<4&&best>1e8;R++)for(int x=X-R-1;x<=X+R+1;x++)for(int y=Y-R-1;y<=Y+R+1;y++)for(int z=Z-R-1;z<=Z+R+1;z++){auto it=g.find(k(x,y,z));if(it!=g.end())for(int j:it->second){V e=cp(p,T[j],T[j+1],T[j+2])-p;best=min(best,dot(e,e));}}r.push_back({sqrtf(best),p});}}
sort(r.begin(),r.end(),[](R a,R b){return a.d>b.d;});size_t N=r.size();int o3=0,o5=0,o1=0;for(auto&x:r){o3+=x.d>.3;o5+=x.d>.5;o1+=x.d>1;}
printf("%s: %zu points, half %.2f, 95%% %.2f, 99%% %.2f, most %.2f; over 0.3 %d, 0.5 %d, 1.0 %d\n",v[1],N,r[N/2].d,r[N/20].d,r[N/100].d,r[0].d,o3,o5,o1);vector<V>sh;for(auto&x:r){if(x.d<.3||sh.size()>=14)break;bool nw=true;for(auto&s:sh)if(dot(s-x.p,s-x.p)<36)nw=false;if(nw){sh.push_back(x.p);printf("   %.2f at %.0f %.0f %.0f\n",x.d,x.p.x,x.p.y,x.p.z);}}}
