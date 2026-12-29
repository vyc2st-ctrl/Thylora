/** Cash App Business takes 2.6% of the payment plus 15 cents. Maryland's rate on digital products is 6%, counted inside the price. */
export const FEE={rate:.026,flat:.15},MD=.06; const cents=x=>Math.round((x+Number.EPSILON)*100)/100;
export function split(price,buyerInMaryland=true,f=FEE){if(!Number.isFinite(price)||price<=0||!Number.isFinite(f.rate)||!Number.isFinite(f.flat)||f.rate<0||f.flat<0)return null;const fee=cents(price*f.rate+f.flat),tax=buyerInMaryland?cents(price-price/(1+MD)):0;return{price:cents(price),fee,tax,kept:cents(price-fee-tax)};}
export const tagOk=t=>/^\$[A-Za-z][A-Za-z0-9_-]{0,19}$/.test(t);
export const cleanTag=t=>{const m=String(t).trim().match(/^(?:https?:\/\/)?(?:cash\.app\/)?\$?([A-Za-z][A-Za-z0-9_-]{0,19})(?:[/?].*)?$/);return m?"$"+m[1]:"";};
export const link=(tag,price)=>tagOk(tag)&&price>0?`https://cash.app/${tag}/${Number.isInteger(price)?price:price.toFixed(2)}`:null;
/** Cash App's own Request, Share link carries the amount. The $Cashtag link is the backup, and the payer can change that amount. */
export const shared=t=>/^https:\/\/cash\.app\/(?!\$)[A-Za-z0-9/_-]+$/.test(String(t).trim());
export const payLink=(t,price,way="cashapp")=>{t=String(t).trim();if(way==="cashapp")return shared(t)?t:link(cleanTag(t),price);if(way==="venmo")return/^https:\/\/(www\.|account\.)?venmo\.com\/[A-Za-z0-9/_?=&.%-]+$/.test(t)?t:null;try{const u=new URL(t);return u.protocol==="https:"&&!u.username?u.href:null;}catch{return null;}};
export const serial=(code,ms,n)=>`EI-${code}-${new Date(ms).toISOString().slice(0,10).replaceAll("-","")}-${String(n).padStart(4,"0")}`;
/** Venmo business profile: 1.9% plus 10 cents, on payments of a dollar or more. */
export const WAYS={cashapp:["Cash App",.026,.15],venmo:["Venmo",.019,.10],other:["Another link",null,null]};
import{ALL}from"../store/shelves.mjs";export const THINGS=ALL.filter(t=>t.price!==null).map(t=>[t.code,t.name,t.price,t.what]);
