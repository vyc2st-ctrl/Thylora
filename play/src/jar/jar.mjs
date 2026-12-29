/** Cash App Business takes 2.6% of the payment plus 15 cents. Maryland's rate on digital products is 6%, counted inside the price. */
export const FEE={rate:.026,flat:.15},MD=.06; const cents=x=>Math.round((x+Number.EPSILON)*100)/100;
export function split(price,buyerInMaryland=true){if(!Number.isFinite(price)||price<=0)return null;const fee=cents(price*FEE.rate+FEE.flat),tax=buyerInMaryland?cents(price-price/(1+MD)):0;return{price:cents(price),fee,tax,kept:cents(price-fee-tax)};}
export const tagOk=t=>/^\$[A-Za-z][A-Za-z0-9_-]{0,19}$/.test(t);
export const cleanTag=t=>{const m=String(t).trim().match(/^(?:https?:\/\/)?(?:cash\.app\/)?\$?([A-Za-z][A-Za-z0-9_-]{0,19})(?:[/?].*)?$/);return m?"$"+m[1]:"";};
export const link=(tag,price)=>tagOk(tag)&&price>0?`https://cash.app/${tag}/${Number.isInteger(price)?price:price.toFixed(2)}`:null;
/** Cash App's own Request, Share link carries the amount. The $Cashtag link is the backup, and the payer can change that amount. */
export const shared=t=>/^https:\/\/cash\.app\/(?!\$)[A-Za-z0-9/_-]+$/.test(String(t).trim());
export const payLink=(t,price)=>shared(t)?String(t).trim():link(cleanTag(t),price);
export const serial=(code,ms,n)=>`EI-${code}-${new Date(ms).toISOString().slice(0,10).replaceAll("-","")}-${String(n).padStart(4,"0")}`;
export const THINGS=[
["ROLL","A roll of ten",1,"Ten little things from our world, a dime each. A joke, a mark, a word, a good morning, a question. One a day, or all at once."],
["GUESS","Guess where I'm going",1,"One trip made for you. You get the numbers. You tell me where I am."],
["ASK","Ask us one",1,"Ask one of our people one question. You get a real answer and where it came from."],
["MORN","Good morning for a week",1,"Seven mornings. Somebody in our world tells you what the day looks like there."],
["NAME","Your name in our marks",1,"Your name, drawn our way. You get the picture to keep."],
["CALL","A call from our world",5,"One of our people calls somebody you love and tells them what you said."],
["FIND","Find what's wrong with it",5,"Send us one thing you keep hearing. We tell you what holds up."],
["PIECE","You have it",5,"The piece missing from the next show. The people on screen are going to need it."],
["PLACE","Put it in our world",5,"Your grandmother's porch. Your first car. We write it in, and it stays."],
["EQ","The two of you, as math",10,"Tell us one true story about you and somebody. We write the equation and teach you how to say it."]];
