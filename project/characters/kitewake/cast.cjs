// All eight in one picture, 2000 x 1130, on the harbour wall at Doorstep
const K=require('./lib.cjs');const {F,B,BC,L,T,hatch,stitch,j,rnd,INK,PAPER,WHITE,O,setPrefix,words,ell}=K;
const NAMES={tam:'TAMSIN DOORSTEP',maud:'MAUD SUNDAY',barnaby:'BARNABY SHRUG',vesna:'VESNA GOAT',fergus:'FERGUS SUNDAY',ilka:'ILKA LADLE',pasco:'PASCO DOORSTEP',jory:'JORY DOORSTEP'};
module.exports=()=>{const {person,extra,wind,cloud}=require('./draw.cjs');const W=2000,H=1130,Z=.58;let s='';
 setPrefix('castbg');
 s+=`<rect width="${W}" height="${H}" fill="#8cc4cb"/>`;
 s+=O(1180,330,250,'#f0c878')+O(1180,330,205,'#f6d998');
 s+=wind('#b4dbda',W,760,13,20,760);
 const isle=(x,y,z,c,d)=>T(F([[-190,0],[-150,-34],[-90,-40],[-60,-92],[-10,-120],[40,-84],[90,-50],[160,-40],[196,0,1],[150,40],[110,110],[50,140],[10,230,1],[-40,150],[-110,110],[-150,40]],c)+F([[-196,0],[-150,-10],[0,-4],[150,-12],[198,0],[150,16],[0,22],[-150,16]],WHITE)+hatch([-120,40],[130,40],[-14,70],9,10,d),x,y,0,z);
 s+=isle(110,330,.85,'#6fa3a0','#5a8c8c')+isle(1560,520,.7,'#6fa3a0','#5a8c8c')+isle(690,240,.42,'#7db0b0','#6a9c9e');
 s+=cloud(230,560,1.5)+cloud(700,600,1.4)+cloud(1130,590,1.5)+cloud(1620,640,1.5)+cloud(1900,720,1.3);
 s+=F([[-20,640],[300,610],[700,640],[1100,612],[1500,640],[2020,610],[2020,1140,1],[-20,1140,1]],WHITE)+hatch([20,700],[1980,700],[60,-14],22,9,'#c5d3d3');
 // back row, then front row: [who, centre x, top y]
 const put=(id,cx,y,z=Z)=>T(person(id),cx-400*z,y,0,z);
 const sign=(id,cx,y,cloth)=>{const[a,b]=NAMES[id].split(' ');const A=words(a,52,INK,{bold:.22}),C=words(b,30,'#8a2f1f',{bold:.2});const w=Math.max(A.w,C.w)/2+34;
  const face=cloth?B([[-w,0,1],[w,-4,1],[w-10,66],[w+4,134,1],[-w-2,140,1],[-w+8,70]],PAPER,5)+stitch([[-w+14,12],[w-14,8]],'#c8902d',4,12,10)
   :B([[-w,0,1],[w,-4,1],[w+4,130,1],[-w-3,134,1]],'#e9c98f',6)+O(-w+13,14,4,INK)+O(w-13,12,4,INK);
  return T(face+T(A.s,0,cloth?26:20)+T(C.s,0,cloth?97:91),cx,y,cloth?j(1.6):j(1))};
 const back=[['barnaby',420,122],['maud',930,128],['vesna',1345,142],['jory',1764,146]];
 const front=[['tam',222,484],['fergus',640,478],['ilka',1140,500],['pasco',1622,500]];
 for(const[id,x,y]of back)s+=put(id,x,y);
 setPrefix('castmid');
 s+=B([[-20,822,1],[600,812],[1300,824],[2020,814,1],[2020,1160,1],[-20,1160,1]],'#ece2cd',5)+B([[-20,800,1],[700,794],[1400,802],[2020,794,1],[2020,836,1],[1300,842],[600,834],[-20,840,1]],WHITE,5)+hatch([10,850],[1990,850],[-8,46],46,8,'#cdbf9f')+hatch([30,960],[1960,1000],[70,-6],24,8,'#cdbf9f','both');
 for(const[id,x,y]of front)s+=put(id,x,y);
 setPrefix('castfront');
 s+=L([[-20,14],[500,26],[1000,20],[1500,26],[2020,12]],9,INK,'none');
 s+=sign('barnaby',240,24,1)+sign('maud',720,24,1)+sign('vesna',1170,24,1)+sign('jory',1590,24,1);
 for(const[id,x]of[['tam',232],['fergus',680],['ilka',1160],['pasco',1660]])s+=sign(id,x,982,0);
 return `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 ${W} ${H}" width="${W}" height="${H}">${s}</svg>`};
