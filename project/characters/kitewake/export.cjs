// node export.cjs   transparent 800x1000 PNGs for the dialogue box, plus cast.png and kites.png. Needs Playwright.
const {chromium}=require('playwright');const fs=require('fs'),path=require('path');
const {MOOD}=require('./draw.cjs');const here=__dirname,out=path.join(here,'export');fs.mkdirSync(out,{recursive:true});
(async()=>{const b=await chromium.launch(),p=await b.newPage();
 const shot=async(svg,w,h,to,clear)=>{await p.setViewportSize({width:w,height:h});
  await p.setContent(`<body style="margin:0;line-height:0"><img width=${w} height=${h} src="data:image/svg+xml;base64,${Buffer.from(svg).toString('base64')}">`);
  await p.waitForFunction(()=>document.images[0].complete);await p.screenshot({path:to,omitBackground:clear});console.log(path.basename(to),Math.round(fs.statSync(to).size/1000)+' kB')};
 for(const id of Object.keys(MOOD))for(const n of[id,`${id}-${MOOD[id]}`]){
  const s=fs.readFileSync(path.join(here,n+'.svg'),'utf8').replace(/<g id="air">.*?<\/g><g id="(?=[a-z]+">)/s,'<g id="');
  await shot(s,800,1000,path.join(out,n+'.png'),true)}
 for(const n of['cast','kites'])await shot(fs.readFileSync(path.join(here,n+'.svg'),'utf8'),2000,1130,path.join(here,n+'.png'),false);
 await b.close()})();
