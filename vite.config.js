import {defineConfig,loadEnv} from 'vite';
import {readFileSync} from 'node:fs';
import {parse} from 'dotenv';
import {createClient} from '@supabase/supabase-js';
import {handle} from './supabase/functions/material-assistant/core.mjs';

// Local development only: the browser sends a user JWT, never the Groq key.
function localMaterialAssistant(mode){
 const env=loadEnv(mode,process.cwd(),'');
 const clientFor=token=>createClient(env.VITE_SUPABASE_URL,env.VITE_SUPABASE_ANON_KEY,{global:{headers:{Authorization:`Bearer ${token}`}},auth:{persistSession:false,autoRefreshToken:false}});
 return {name:'local-material-assistant',configureServer(server){server.middlewares.use('/api/material-assistant',async(req,res)=>{
  if(req.method!=='POST'){res.writeHead(405,{'Content-Type':'application/json'});res.end(JSON.stringify({error:'Only POST is supported.'}));return}
  try{
   const chunks=[];let size=0;for await(const chunk of req){size+=chunk.length;if(size>8192){res.writeHead(413,{'Content-Type':'application/json'});res.end(JSON.stringify({error:'Your request is too long.'}));return}chunks.push(chunk)}
   let secret={};try{secret=parse(readFileSync('supabase/functions/.env'))}catch{}
   const request=new Request('http://localhost/api/material-assistant',{method:'POST',headers:{authorization:req.headers.authorization||'', 'content-type':req.headers['content-type']||'application/json'},body:Buffer.concat(chunks)});
   const result=await handle(request,{apiKey:secret.GROQ_API_KEY||'',model:secret.GROQ_MODEL||'openai/gpt-oss-20b',fetch,authenticate:async token=>{const {data,error}=await clientFor(token).auth.getUser(token);return !error&&!!data.user},quota:async token=>{const {data,error}=await clientFor(token).rpc('consume_ai_quota');if(error)throw error;return data===true}});
   res.writeHead(result.status,{'Content-Type':'application/json','Cache-Control':'no-store'});res.end(await result.text());
  }catch{res.writeHead(503,{'Content-Type':'application/json','Cache-Control':'no-store'});res.end(JSON.stringify({error:'Local AI assistance is unavailable. Please try again.'}))}
 })}};
}
export default defineConfig(({mode})=>({plugins:[localMaterialAssistant(mode)]}));
