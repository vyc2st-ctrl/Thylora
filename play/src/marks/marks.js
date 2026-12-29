import {MARKS} from "./marks.mjs";
const $=s=>document.querySelector(s),all=MARKS.flatMap(g=>g[1]),by=Object.fromEntries(all.map(m=>[m[0],m]));let line=[];
const svg=m=>`<svg viewBox="0 0 48 48" aria-hidden="true"><path class="l" d="${m[4]}"/>${m[5]?`<path class="b" d="${m[5]}"/>`:""}${m[3].map(d=>`<circle cx="${d[0]}" cy="${d[1]}" r="4.4"/>`).join("")}</svg>`;
$("#all").innerHTML=MARKS.map(([t,l])=>`<section><h2>${t}</h2><div class="g">${l.map(m=>`<button data-m="${m[0]}">${svg(m)}<b>${m[1]}</b><span>${m[2]}</span></button>`).join("")}</div></section>`).join("");
function paint(){$("#tray").innerHTML=line.length?line.map(k=>svg(by[k])).join(""):"<i>Tap a few. Say something.</i>";$("#say").textContent=line.map(k=>by[k][1]).join(" · ");document.querySelectorAll("#bar button").forEach(b=>b.disabled=!line.length);}
document.onclick=e=>{const b=e.target.closest("[data-m]");if(b&&line.length<12){line.push(b.dataset.m);paint();}};
$("#undo").onclick=()=>{line.pop();paint();};
const draw=()=>new Promise(ok=>{const s=220,c=document.createElement("canvas"),x=c.getContext("2d");c.width=s*line.length+40;c.height=s+40;x.fillStyle="#fffdf6";x.beginPath();x.roundRect(0,0,c.width,c.height,36);x.fill();line.forEach((k,i)=>{const m=by[k];x.save();x.translate(20+i*s+14,34);x.scale(4,4);x.lineWidth=3.4;x.lineCap=x.lineJoin="round";x.strokeStyle="#1d1a2b";x.stroke(new Path2D(m[4]));if(m[5]){x.strokeStyle="#1f5fd0";x.stroke(new Path2D(m[5]));}x.fillStyle="#e08a00";m[3].forEach(d=>{x.beginPath();x.arc(d[0],d[1],4.4,0,7);x.fill();});x.restore();});c.toBlob(ok,"image/png");});
const save=async()=>{const a=document.createElement("a");a.href=URL.createObjectURL(await draw());a.download="our-marks.png";a.click();setTimeout(()=>URL.revokeObjectURL(a.href),4e3);};
$("#save").onclick=async()=>{await save();$("#note").textContent="Saved as a picture.";};
$("#copy").onclick=async()=>{try{await navigator.clipboard.write([new ClipboardItem({"image/png":draw()})]);$("#note").textContent="Copied. Paste it in your text.";}catch{await save();$("#note").textContent="This one won't copy pictures, so I saved it.";}};
paint();window.__n=all.length;
