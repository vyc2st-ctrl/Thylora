// Stillwall Round: one set of numbers. The doll house, the drawing, the truck list and the cost sheet all read from here.
const T=Math.tan(Math.PI/8);
export const A={heart:6,ring:10,in:21,out:22,wall:9,psf:100}; // feet from the middle to the flat of each eight-sided line; 8 inches of concrete at 150 lb a cubic foot is 100 lb a square foot
export const side=a=>2*a*T, area=a=>8*a*a*T;
export const ROOMS=['Front room','Table','Kitchen','Work room','Bedroom one','Bedroom two','Bedroom three','Big bath'];
export const FACING=['south','southeast','east','northeast','north','northwest','west','southwest'];
const OPEN=[[0,1],[1,2]];
// doors: who they join. Every room opens straight outside and also onto the ring. The first drawing gave the Still Room two doors onto the same ring, and the check below caught it: fire in the ring and nobody in there gets out. So its north door goes to the little hall, and from there to Bedroom one and out.
export const DOORS=[...ROOMS.flatMap((r,i)=>[{id:`${r} to outside`,a:r,b:'outside'},{id:i===4?`${r} to the little hall`:`${r} to the ring`,a:r,b:i===4?'little hall':'ring'}]),{id:'Still Room, south door',a:'Still Room',b:'ring'},{id:'Still Room, north door',a:'Still Room',b:'little hall'},{id:'Little hall to the ring',a:'little hall',b:'ring'},...OPEN.map(([i,j])=>({id:`${ROOMS[i]} to ${ROOMS[j]}`,a:ROOMS[i],b:ROOMS[j]}))];
export function out(from,{door,place}={}){const seen=new Set([from]),q=[from];while(q.length){const p=q.pop();for(const d of DOORS){if(d.id===door)continue;const n=d.a===p?d.b:d.b===p?d.a:null;if(!n||seen.has(n)||n===place)continue;if(n==='outside')return true;seen.add(n);q.push(n)}}return false}
// everybody gets out: every place, with nothing wrong, with each door stuck, and with each other place on fire
export function everybody(){const places=[...ROOMS,'ring','little hall','Still Room'];let tries=0;const fail=[];for(const p of places){for(const o of [{},...DOORS.map(d=>({door:d.id})),...places.map(x=>({place:x}))]){tries++;if(!out(p,o))fail.push([p,o.door||o.place])}}return{places:places.length,tries,fail,S:fail.length?0:1}}
// pieces: name, how many, square feet each, pounds each
export const wedge=(side(A.heart)+side(A.out))/2*(A.out-A.heart);
export const PIECES=[['Outside wall',8,side(A.out)*A.wall],['Still Room wall',8,side(A.heart)*A.wall],['Floor piece',16,wedge/2],['Still Room floor',1,area(A.heart)],['Roof piece',16,wedge/2],['Still Room roof',1,area(A.heart)]].map(([n,c,s])=>({n,c,sf:s,lb:s*A.psf}));
export const TOTAL={sf:area(A.out),lb:PIECES.reduce((a,p)=>a+p.c*p.lb,0),n:PIECES.reduce((a,p)=>a+p.c,0)};
TOTAL.yards=TOTAL.lb/150/27;TOTAL.floats=TOTAL.lb/62.4/TOTAL.sf;
export const LOAD=45000;
export function loads(){const all=PIECES.flatMap(p=>Array(p.c).fill(p)).sort((a,b)=>b.lb-a.lb),L=[];for(const p of all){let t=L.find(t=>t.lb+p.lb<=LOAD);if(!t)L.push(t={lb:0,p:[]});t.lb+=p.lb;t.p.push(p.n)}return L}
export const ROAD={miles:45.5,perMile:2.336,trucks:loads().length};ROAD.total=ROAD.trucks*2*ROAD.miles;ROAD.cost=ROAD.total*ROAD.perMile;
export const CRANE={hours:24,rate:450};CRANE.cost=CRANE.hours*CRANE.rate;
const U={n:'https://www.nahb.org/news-and-economics/housing-economics-plus/special-studies/special-studies-pages/cost-of-constructing-a-home-in-2024',p:'https://www.thepricer.org/precast-concrete-cost/',s:'https://www.energysage.com/local-data/solar-panel-cost/md',b:'https://www.energysage.com/local-data/energy-storage-cost/',m:'https://findlandsurveyor.com/guides/land-survey-cost-maryland/',g:'https://www.angi.com/articles/geotechnical-report-cost.htm'};
export const LINKS={...U,truck:'https://www.fleetowner.com/operations/article/55392569/atri-report-breaks-down-class-8-truck-operating-costs-by-region-and-expense-category',road:'https://www.mapsof.net/distance/baltimore-to-perryville-md',crane:'https://buildermuse.com/commercial/mobile-crane-rental-cost-per-day-2026/',use:'https://www.eia.gov/todayinenergy/detail.php?id=65244',oct:'https://en.wikipedia.org/wiki/Octagon_house',land:'https://en.wikipedia.org/wiki/1652_Articles_of_Peace_and_Friendship',plan:'https://www.costtobuildhouse.com/what-does-a-custom-house-plan-include'};
const k=TOTAL.sf/2647,w=n=>PIECES.find(p=>p.n===n),sf=(...n)=>n.reduce((a,x)=>a+w(x).c*w(x).sf,0),same=v=>[v,v];
const R=Math.round,each=(q,a,b)=>[R(q*a),R(q*b)];
export const COST=[
 ['Land','A finished lot',...same(91057),'National average for a finished lot, 2024. Ours has no price yet.',U.n],
 ['Land','Boundary survey',600,2000,'Range for a Maryland house lot, 2026',U.m],
 ['Land','Height survey',800,2500,'Range for Maryland, by lot size and slope',U.m],
 ['Land','Soil report',2000,3500,'Two or three borings and a lab',U.g],
 ['Land','Site work and fees',...same(32719),'National average, 2024, used whole because it does not shrink with the house',U.n],
 ['Shell','Outside walls, set in place',...each(sf('Outside wall'),45,100),`${R(sf('Outside wall')).toLocaleString('en-US')} square feet at $45 to $100`,U.p],
 ['Shell','Still Room walls, set in place',...each(sf('Still Room wall'),25,60),`${R(sf('Still Room wall'))} square feet at $25 to $60`,U.p],
 ['Shell','Floor and roof, set in place',...each(sf('Floor piece','Still Room floor','Roof piece','Still Room roof'),15,35),`${R(sf('Floor piece','Still Room floor','Roof piece','Still Room roof')).toLocaleString('en-US')} square feet at $15 to $35. That price is for hollow plank. Ours is solid.`,U.p],
 ['Shell','Foundation',...same(R(44748*k)),'National average, 2024, cut to our size',U.n],
 ['Inside','Plumbing',...same(R(27180*k)),'National average, 2024, cut to our size',U.n],
 ['Inside','Electric',...same(R(27383*k)),'National average, 2024, cut to our size',U.n],
 ['Inside','Heating and air',...same(R(26938*k)),'National average, 2024, cut to our size',U.n],
 ['Inside','Windows and doors',...same(R(15990*k)),'National average, 2024, cut to our size. We have eight outside doors, so ours will run higher.',U.n],
 ['Inside','Floors, cabinets, paint, trim',...same(R(103391*k)),'National average, 2024, cut to our size',U.n],
 ['Power','Sun panels, 13.26 kilowatts',...same(33831),'Maryland average with the work, November 2026',U.s],
 ['Power','Battery wall, 30 kilowatt hours',...same(30*1128),'30 at $1,128 each, first half of 2026',U.b]
].map(([g,n,lo,hi,how,src])=>({g,n,lo,hi,how,src}));
export const SUM=COST.reduce((a,c)=>[a[0]+c.lo,a[1]+c.hi],[0,0]);
export const OPEN_AMOUNT=['The gate and the wall around the lot','Glass that goes dark from the outside','Heated floors','The silent air system','Shutoffs for fire, smoke, gas and water that work alone','The bird homes','Steel, bolts and the poured seam','An Earth engineer to check and stamp it','The builder\'s own pay and overhead','Hours the trucks and the crew spend waiting'];
// the lot, walked corner to corner in feet: it has to end where it started
export const LOT=[['North',120,0],['East',0,0]];
export const WALK=[{go:'north 12° east',ft:160,b:12},{go:'south 78° east',ft:120,b:102},{go:'south 12° west',ft:160,b:192},{go:'north 78° west',ft:120,b:282}];
export function closes(){let x=0,y=0;for(const l of WALK){x+=l.ft*Math.sin(l.b*Math.PI/180);y+=l.ft*Math.cos(l.b*Math.PI/180)}return Math.hypot(x,y)}
export const LOTSF=160*120;
