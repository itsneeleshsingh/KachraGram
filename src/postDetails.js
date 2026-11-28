export function socialTables(post){return post?.demo?{likes:'demo_post_likes',comments:'demo_post_comments'}:{likes:'post_likes',comments:'post_comments'}}
export function detailFacts(post){
 const facts=[];const add=(label,value)=>facts.push({label,value:value||'Not specified'});
 if(post.category==='Available'||post.category==='Wanted'){
  add('Material',post.material);add('Quantity',post.quantity!=null?`${post.quantity} ${post.unit||''}`.trim():null);
  if(post.category==='Available'){add('Moisture',post.moisture);add('Sorting',post.sorting)}
  add('General location',post.location);add(post.category==='Available'?'Available until':'Preferred date',post.relevant_date?formatDate(post.relevant_date):null);
 }else{add(post.category==='Made from Waste'?'Materials used':'Related material',post.material);add('General location',post.location)}
 return facts;
}
export function formatDate(value){if(!value)return '';const str=String(value);const d=str.length===10?new Date(`${str}T12:00:00`):new Date(str);return Number.isNaN(d.getTime())?str:d.toLocaleDateString(undefined,{day:'numeric',month:'short',year:'numeric'})}
