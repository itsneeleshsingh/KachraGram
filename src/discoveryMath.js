export function distanceKm(a,b){const rad=x=>x*Math.PI/180;const dLat=rad(b.latitude-a.latitude),dLon=rad(b.longitude-a.longitude);const h=Math.sin(dLat/2)**2+Math.cos(rad(a.latitude))*Math.cos(rad(b.latitude))*Math.sin(dLon/2)**2;return 6371*2*Math.asin(Math.min(1,Math.sqrt(h)))}
export function matches(p,{material,radius,date,origin}){return !!origin&&!!p.place&&distanceKm(origin,p.place)<=Number(radius)&&(!material.trim()||`${p.material||''} ${p.title||''}`.toLowerCase().includes(material.trim().toLowerCase()))&&(!date||!p.relevant_date||p.relevant_date>=date)}
export function totalsByUnit(items){return items.reduce((acc,p)=>{const unit=(p.unit||'unspecified').trim().toLowerCase();acc[unit]=(acc[unit]||0)+Number(p.quantity||0);return acc},{})}

export function sameMaterial(a,b){const normalise=s=>(s||'').trim().toLowerCase().replace(/\s+/g,' ');return !!normalise(a)&&normalise(a)===normalise(b)}
