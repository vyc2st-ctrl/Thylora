const $=s=>document.querySelector(s),N=v=>Math.round(v).toLocaleString('en-US'),C=document.getElementById('c'),g=C.getContext('2d');
const Tn=Math.tan(Math.PI/8);let rot=.45,tilt=.62,lift=0,zoom=1,pick=null,boxes=[],night=false;
// wedge i: middle direction. 0 is south, toward us
const dir=i=>Math.PI/2-i*Math.PI/4;const pt=(i,u,v)=>{const a=dir(i),c=Math.cos(a),s=Math.sin(a);return[c*v-s*u,s*v+c*u]};
const quad=(i,u0,u1,v0,v1)=>[pt(i,u0,v0),pt(i,u1,v0),pt(i,u1,v1),pt(i,u0,v1)];
const trap=(i,v0,v1,a=-1,b=1)=>[pt(i,a*v0*Tn,v0),pt(i,b*v0*Tn,v0),pt(i,b*v1*Tn,v1),pt(i,a*v1*Tn,v1)];
const S=[],add=(k,p,z0,z1,col,o={})=>S.push({k,p,z0,z1,col,...o});
const oct=a=>Array.from({length:8},(_,i)=>pt(i,-a*Tn,a)).reverse();
// lot
const lot=[[-60,-80],[60,-80],[60,80],[-60,80]];add('yard',lot,-1.4,-1,'#5f7f4b',{flat:1});
add('yard',[[2.3,22],[6.8,22],[6.8,80],[2.3,80]],-1,-.9,'#b9a888',{flat:1});
for(const[x0,y0,x1,y1]of[[-60,-80,60,-79],[-60,-80,-59,80],[59,-80,60,80],[-60,79,-4.5,80],[13.5,79,60,80]]){const L=Math.max(x1-x0,y1-y0),n=Math.ceil(L/12);for(let i=0;i<n;i++){const h=x1-x0>y1-y0,a=h?x0+i*L/n:x0,b=h?a+L/n:x1,c=h?y0:y0+i*L/n,d=h?y1:c+L/n;add('gate',[[a,c],[b,c],[b,d],[a,d]],-1,3,'#a89a86')}}
add('gate',[[-4.5,79.2],[4.5,79.2],[4.5,79.8],[-4.5,79.8]],-1,3,'#3d4a52');add('gate',[[4.5,79.2],[13.5,79.2],[13.5,79.8],[4.5,79.8]],-1,3,'#3d4a52');
const FL=['#c79a63','#c79a63','#bfae92','#a9a69c','#b98d68','#b98d68','#b98d68','#9fb4b8'];
for(let i=0;i<8;i++){add('ring',trap(i,6,10),-1,0,'#d8c39c',{flat:1});add(i===7||i===2?'water':i===3?'battery':'furniture',trap(i,10,22),-1,0,FL[i],{flat:1,room:i})}
add('heart',oct(6),-1,.02,'#f0cf7a',{flat:1});
const W=(k,i,u0,u1,v0,v1,col,z1=4,z0=0,m=3)=>{const n=Math.max(1,Math.ceil((u1-u0)/m));for(let j=0;j<n;j++)add(k,quad(i,u0+(u1-u0)*j/n,u0+(u1-u0)*(j+1)/n,v0,v1),z0,z1,col)};
let H=4;function walls(h){for(let i=S.length-1;i>=0;i--)if(S[i].w)S.splice(i,1);const n0=S.length;
 for(let i=0;i<8;i++){const o=22*Tn,s=o-.4;W('outside',i,-s,-6.3,21,22,'#e9dfca',h);W('door',i,-6.3,-2.8,21.3,21.8,i?'#7c4a2c':'#a3372b',Math.min(h,7));if(h>7)W('outside',i,-6.3,-2.8,21,22,'#e9dfca',h,7);W('outside',i,-2.8,-.4,21,22,'#e9dfca',h);W('outside',i,-.4,5.2,21,22,'#e9dfca',2.6);W('window',i,-.4,5.2,21.3,21.7,'#7fb0c9',Math.min(h,7.2),2.6);if(h>7.2)W('outside',i,-.4,5.2,21,22,'#e9dfca',h,7.2);W('outside',i,5.2,s,21,22,'#e9dfca',h);
  if(h>8.4){W('birds',i,6,7.2,22,22.5,'#b5623c',8.6,7.7);W('birds',i,-8.4,-7.2,22,22.5,'#b5623c',8.6,7.7)}
  // Still Room, with doors south and north
  const r=6*Tn;if(i===0||i===4){W('heart',i,-r,-1.6,5.4,6,'#e3ab37',h);W('heart',i,1.6,r,5.4,6,'#e3ab37',h);if(h>7)W('heart',i,-1.6,1.6,5.4,6,'#e3ab37',h,7)}else W('heart',i,-r,r,5.4,6,'#e3ab37',h);
  // walls between rooms, open from the front room through the table to the kitchen
  if(![0,1].includes(i)){const a=dir(i)-Math.PI/8,c=Math.cos(a),q=Math.sin(a),R0=10/Math.cos(Math.PI/8),R1=21/Math.cos(Math.PI/8);for(let j=0;j<5;j++){const x=R0+(R1-R0)*j/5,y=R0+(R1-R0)*(j+1)/5,t=.17;add('ring',[[c*x-q*-t,q*x+c*-t],[c*y-q*-t,q*y+c*-t],[c*y-q*t,q*y+c*t],[c*x-q*t,q*x+c*t]],0,h,'#f6f0e2')}}
  if(i>2){const b=10*Tn;W('ring',i,-b,-1.6,10,10.35,'#f6f0e2',h);W('ring',i,1.6,b,10,10.35,'#f6f0e2',h)}}
 // the little hall: closes the ring off on both sides of Bedroom one's door
 for(const s of[-1,1]){const u=s*3;for(let j=0;j<2;j++)add('heart',quad(4,u-.17,u+.17,6+2*j,8+2*j),0,h,'#f0cf7a')}
 for(let i=n0;i<S.length;i++)S[i].w=1}
const F=(i,u0,u1,v0,v1,z,col='#6f8fb0',k='furniture',z0=0)=>add(k,quad(i,u0,u1,v0,v1),z0,z,col);
F(0,-4,4,12,14.6,1.5,'#7d4f3a');F(0,-5.4,-4,12,14.6,2.4,'#6b4231');F(0,5.2,7.4,15,18.4,1.5,'#7d4f3a');F(0,-1.6,1.6,16,18,1.2,'#caa06b');
F(1,-3.4,3.4,14,17.4,2.4,'#9b6a3f');for(const u of[-2.2,0,2.2]){F(1,u-.7,u+.7,12.2,13.4,1.6,'#c9b38c');F(1,u-.7,u+.7,18,19.2,1.6,'#c9b38c')}
F(2,-1.2,5.6,19,21,3,'#dcd3c0');F(2,5.8,8,16.8,19.4,3,'#dcd3c0');F(2,-2.4,2.4,14,16.2,3,'#e6dcc6');F(2,1.6,3.6,19.1,20.8,3.1,'#2f3437');
F(3,4.6,7.6,18.4,20.8,3.4,'#eef0f0','water');F(3,-7.9,-7,12,20,.1,'#444');F(3,1,4.4,19.4,21,3.8,'#2f6f62','battery');F(3,-1.8,2.6,13,15.4,2.8,'#a07a4e');
for(const i of[4,5,6]){F(i,-1,4,14.2,20.6,1.8,'#54708f');F(i,-1,4,18.9,20.6,2.2,'#f1ece0');F(i,-6.2,-4,12,15.6,3.6,'#8d6b48')}
F(7,1.6,4.4,14.8,20.6,1.7,'#f4f6f6','water');F(7,-3.6,-1.4,11,13.2,2.6,'#dfe6e6','water');F(7,-5.6,-4,14,16,1.5,'#f4f6f6','water');
F(0,-3.4,-.6,-.4,4.6,1.7,'#f4f6f6','water');F(0,1.4,3,-3.6,-2,1.5,'#f4f6f6','water');
walls(H);const ROOFBASE=S.length;
function roof(){for(let i=S.length-1;i>=0;i--)if(S[i].r)S.splice(i,1);if(lift>=1)return;const z=9+lift*26,n=S.length;for(let i=0;i<8;i++){add('roof',trap(i,6,22.6,-1,0),z,z+.67,'#c9c4b8');add('roof',trap(i,6,22.6,0,1),z,z+.67,'#c2bcaf')}add('roof',oct(6),z,z+.9,'#d9b04c');
 let c=0;for(const i of[0,1,7,2,6])for(let r=0;r<2;r++)for(let j=0;j<4&&c<34;j++){if(r===0&&j>2)continue;const w=r?3.4:3.4,u=(j-(r?2:1.5))*3.6;add('sun',quad(i,u,u+w,r?16.2:9.6,r?21.9:15.3),z+.7,z+.95,'#1f3a5f');c++}
 for(let i=n;i<S.length;i++)S[i].r=1}
roof();
const shade=(h,f)=>{const n=parseInt(h.slice(1).length===3?h.slice(1).replace(/./g,'$&$&'):h.slice(1),16);return`rgb(${[n>>16,n>>8&255,n&255].map((v,i)=>Math.min(255,v*f*(night?[.45,.52,.78][i]:1))|0)})`};
function draw(){const w=C.clientWidth,h=C.clientHeight,d=devicePixelRatio||1;C.width=w*d;C.height=h*d;g.setTransform(d,0,0,d,0,0);
 const k=Math.min(w/56,h/44)*zoom,cr=Math.cos(rot),sr=Math.sin(rot),st=Math.sin(tilt),ct=Math.cos(tilt);
 const P=([x,y],z)=>{const X=x*cr-y*sr,Y=x*sr+y*cr;return[w/2+X*k,h*.54+Y*k*st-z*k*ct,Y*ct+z*st]};
 g.clearRect(0,0,w,h);const faces=[];
 for(const s of S){const n=s.p.length,b=s.p.map(p=>P(p,s.z0)),t=s.p.map(p=>P(p,s.z1));const layer=s.flat?0:s.r?2:1;
  const cy=s.p.reduce((a,p)=>a+p[0]*sr+p[1]*cr,0)/n;
  if(!s.flat||s.z0>-1.3)for(let i=0;i<n;i++){const j=(i+1)%n,q=[b[i],b[j],t[j],t[i]];let ar=0;for(let m=0;m<4;m++)ar+=q[m][0]*q[(m+1)%4][1]-q[(m+1)%4][0]*q[m][1];const nx=s.p[j][1]-s.p[i][1],ny=-(s.p[j][0]-s.p[i][0]);const cen=s.p.reduce((a,p)=>[a[0]+p[0]/n,a[1]+p[1]/n],[0,0]),mx=(s.p[i][0]+s.p[j][0])/2-cen[0],my=(s.p[i][1]+s.p[j][1])/2-cen[1],sg=nx*mx+ny*my<0?-1:1,NX=nx*sg,NY=ny*sg;const Ny=NX*sr+NY*cr;if(Ny<=0)continue;const Nx=(NX*cr-NY*sr)/Math.hypot(NX,NY);faces.push({s,q,d:cy,z:s.z0,L:layer,f:.68+.16*(Nx+1)/2,o:0})}
  faces.push({s,q:t,d:cy,z:s.z0,L:layer,f:1.02,o:1})}
 faces.sort((a,b)=>a.L-b.L||(a.L===0?0:a.L===2?a.z-b.z||a.d-b.d:a.d-b.d||a.z-b.z||a.o-b.o));boxes=faces;
 for(const f of faces){g.beginPath();f.q.forEach((p,i)=>i?g.lineTo(p[0],p[1]):g.moveTo(p[0],p[1]));g.closePath();const lit=night&&f.s.k==='window';g.globalAlpha=f.s.k==='window'?(lit?.95:.62):1;g.fillStyle=lit?'#ffd98a':pick&&f.s.k===pick?shade('#ffcf4a',f.f):shade(f.s.col,f.f);g.fill();g.globalAlpha=1;g.strokeStyle=f.s.flat?'rgba(40,30,15,.12)':'rgba(40,30,15,.28)';g.lineWidth=.6;g.stroke()}
 if(H<9||lift>=1){g.textAlign='center';for(let i=0;i<8;i++){const p=P(pt(i,0,15.6),H<9?3.6:0);tag(ROOMS[i],p,k)}tag('Still Room',P([0,0],3.6),k)}}
function tag(t,p,k){g.font=`700 ${Math.max(10,Math.min(14,k*1.05))}px system-ui,sans-serif`;const w=g.measureText(t).width+12;g.fillStyle='rgba(20,16,10,.78)';g.beginPath();g.roundRect(p[0]-w/2,p[1]-10,w,19,9);g.fill();g.fillStyle='#fff6df';g.fillText(t,p[0],p[1]+4)}
function show(k){pick=k;const p=PARTS[k];$('#say').innerHTML=`<h2>${p.t}</h2><p class="who">${p.who}, ${p.job}</p><p class="q">“${p.say}”</p><dl><dt>Made of</dt><dd>${p.made}</dd><dt>Still missing</dt><dd>${p.miss}</dd><dt>${p.who.split(' ')[0]} asks you</dt><dd>${p.ask}</dd></dl>`;draw()}
let down=null,mv=0;const ps=new Map();let pd=0;
C.onpointerdown=e=>{C.setPointerCapture(e.pointerId);ps.set(e.pointerId,[e.offsetX,e.offsetY]);down=[e.offsetX,e.offsetY];mv=0};
C.onpointermove=e=>{if(!ps.has(e.pointerId))return;const o=ps.get(e.pointerId),x=e.offsetX,y=e.offsetY;ps.set(e.pointerId,[x,y]);if(ps.size===2){const[a,b]=[...ps.values()],n=Math.hypot(a[0]-b[0],a[1]-b[1]);if(pd)zoom=Math.max(.28,Math.min(3,zoom*n/pd));pd=n;mv=99}else{rot-=(x-o[0])*.008;tilt=Math.max(.28,Math.min(1.45,tilt+(y-o[1])*.006));mv+=Math.abs(x-o[0])+Math.abs(y-o[1])}draw()};
C.onpointerup=C.onpointercancel=e=>{ps.delete(e.pointerId);pd=0;if(mv<6&&e.type==='pointerup'){for(let i=boxes.length-1;i>=0;i--){const q=boxes[i].q;let c=false;for(let a=0,b=q.length-1;a<q.length;b=a++)if((q[a][1]>e.offsetY)!==(q[b][1]>e.offsetY)&&e.offsetX<(q[b][0]-q[a][0])*(e.offsetY-q[a][1])/(q[b][1]-q[a][1])+q[a][0])c=!c;if(c){show(boxes[i].s.k);break}}}};
C.addEventListener('wheel',e=>{e.preventDefault();zoom=Math.max(.28,Math.min(3,zoom*(e.deltaY<0?1.08:.93)));draw()},{passive:false});
const view=v=>{document.querySelectorAll('[data-v]').forEach(b=>b.setAttribute('aria-pressed',b.dataset.v===v));if(v==='whole'){H=9;lift=0;zoom=1;tilt=.55}if(v==='lift'){H=9;lift=.42;zoom=.8;tilt=.5}if(v==='in'){H=4;lift=1;zoom=1.12;tilt=.95}if(v==='lot'){H=9;lift=0;zoom=.32;tilt=.8}walls(H);roof();draw()};
document.querySelectorAll('[data-v]').forEach(b=>b.onclick=()=>view(b.dataset.v));$('#night').onclick=e=>{night=!night;e.target.setAttribute('aria-pressed',night);document.body.classList.toggle('night',night);draw()};
$('#parts').innerHTML=Object.entries(PARTS).map(([k,p])=>`<button data-k="${k}">${p.t}</button>`).join('');$('#parts').onclick=e=>{const k=e.target.dataset.k;if(k)show(k)};
document.querySelectorAll('nav button').forEach(b=>b.onclick=()=>{document.querySelectorAll('nav button').forEach(x=>x.setAttribute('aria-selected',x===b));document.querySelectorAll('main>section').forEach(s=>s.hidden=s.id!==b.dataset.t);if(b.dataset.t==='house')draw();scrollTo(0,0)});
// the way out: try it yourself
const E=everybody();$('#tries').textContent=N(E.tries);const opt=(l,z)=>`<option value="">${z}</option>`+l.map(x=>`<option>${x}</option>`).join('');const places=[...ROOMS,'Still Room','ring','little hall'];
$('#from').innerHTML=places.map(x=>`<option>${x}</option>`).join('');$('#fire').innerHTML=opt(places,'nowhere');$('#stuck').innerHTML=opt(DOORS.map(d=>d.id),'none');
const tryit=()=>{const f=$('#from').value,p=$('#fire').value||undefined,d=$('#stuck').value||undefined,ok=out(f,{door:d,place:p===f?undefined:p});$('#res').textContent=ok?`Out. Whoever is in the ${f.toLowerCase()} still has a way.`:`No way out. With both of those at once, the ${f.toLowerCase()} is closed in. That is the next thing to fix.`;$('#res').className=ok?'ok':'no'};['from','fire','stuck'].forEach(i=>$('#'+i).onchange=tryit);tryit();
new ResizeObserver(draw).observe(C);view('in');show('heart');
