/** SELL = SAMPLE × MADE OF × PROOF × LABEL × MAKER × SHIP × PICTURE. A zero means it stays off the shelf. */
export const ASKS={sample:"Did one of ours hold it in their hands?",madeOf:"What is it made of, by weight?",proof:"Who tested it, and where's the paper?",label:"Does the tag say the same thing?",maker:"Who made it, and where?",shipDays:"How many days till it lands?",picture:"Is that the real thing in the picture?"};
export function zeros(g){const z=[];for(const k of ["sample","proof","maker","picture"])if(!g?.[k])z.push(k);const m=Array.isArray(g?.madeOf)?g.madeOf:[],sum=m.reduce((a,x)=>a+(+x[1]||0),0);if(!m.length||Math.abs(sum-100)>.01)z.push("madeOf");if(!g?.label||String(g.label).trim().toLowerCase()!==say(m).toLowerCase())z.push("label");if(!(Number.isFinite(g?.shipDays)&&g.shipDays>0))z.push("shipDays");if(g?.lied)z.push("lied");return z;}
export const say=m=>[...m].sort((a,b)=>b[1]-a[1]).map(([n,p])=>`${p}% ${n}`).join(", ");
/** One lie about what something is made of and we never buy from them again. */
export const canBuyFrom=s=>!s?.lied;
/** Weigh it, drop it in water, read how far the water rises. Copper is 8.96 grams for every milliliter. */
export const COPPER=8.96;export const density=(grams,ml)=>grams>0&&ml>0?grams/ml:null;
export const maybeCopper=(g,ml)=>{const d=density(g,ml);return d===null?null:Math.abs(d-COPPER)/COPPER<=.03;};
