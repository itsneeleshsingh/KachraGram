import { createClient } from 'npm:@supabase/supabase-js@2';
import { handle } from './core.mjs';
const url = Deno.env.get('SUPABASE_URL') || '';
const anonKey = Deno.env.get('SUPABASE_ANON_KEY') || '';
const clientFor = (token: string) => createClient(url, anonKey, {global:{headers:{Authorization:`Bearer ${token}`}},auth:{persistSession:false,autoRefreshToken:false}});
Deno.serve((req: Request) => handle(req, {
 apiKey: Deno.env.get('GROQ_API_KEY') || '',
 model: Deno.env.get('GROQ_MODEL') || 'openai/gpt-oss-20b',
 fetch,
 authenticate: async (token: string) => {const {data,error}=await clientFor(token).auth.getUser(token);return !error && !!data.user},
 quota: async (token: string) => {const {data,error}=await clientFor(token).rpc('consume_ai_quota');if(error)throw error;return data===true}
}));
