#include <cstdio>
#include <cmath>
#include <map>
#include <vector>
#include <tuple>
#include <algorithm>
using namespace std;struct V{float x,y,z;};typedef tuple<int,int,int> K;
int main(int n,char**v){FILE*f=fopen(v[1],"rb");vector<V>A(20000000/12*4);A.resize(fread(A.data(),12,A.size(),f));map<K,int>id;auto k=[&](V p){K q(round(p.x*100),round(p.y*100),round(p.z*100));auto it=id.emplace(q,id.size());return it.first->second;};vector<V>P;map<pair<int,int>,int>e;map<int,V>at;
for(size_t i=0;i<A.size();i+=3){int q[3];for(int j=0;j<3;j++){q[j]=k(A[i+j]);at[q[j]]=A[i+j];}if(q[0]==q[1]||q[1]==q[2]||q[0]==q[2])continue;for(int j=0;j<3;j++)e[{q[j],q[(j+1)%3]}]++;}
int o=0;double len=0;vector<pair<float,V>>w;for(auto&x:e){auto r=e.find({x.first.second,x.first.first});int b=r==e.end()?0:r->second;if(x.second>b){V a=at[x.first.first],c=at[x.first.second];float l=sqrt((a.x-c.x)*(a.x-c.x)+(a.y-c.y)*(a.y-c.y)+(a.z-c.z)*(a.z-c.z));o++;len+=l;w.push_back({l,a});}}
sort(w.begin(),w.end(),[](auto&a,auto&b){return a.first>b.first;});printf("%s open edges %d, %.0f m\n",v[1],o,len);for(int i=0;i<min<int>(12,w.size());i++)printf("  %.2f m at %.0f %.0f %.0f\n",w[i].first,w[i].second.x,w[i].second.y,w[i].second.z);}
