


const enc=new TextEncoder();
const u16=v=>new Uint8Array([v&255,(v>>8)&255]);
const u32=v=>new Uint8Array([v&255,(v>>8)&255,(v>>16)&255,(v>>24)&255]);
const cat=(...a)=>{const out=new Uint8Array(a.reduce((n,x)=>n+x.length,0));let o=0;for(const x of a){out.set(x,o);o+=x.length}return out};
const pstr=s=>{const b=typeof s==='string'?enc.encode(s):s;return cat(u16(b.length),b)};
async function hmac(key,msg){const k=await crypto.subtle.importKey('raw',key,{name:'HMAC',hash:'SHA-256'},false,['sign']);return new Uint8Array(await crypto.subtle.sign('HMAC',k,msg))}
async function agoraToken(appId,cert,channel,uid){
 const issue=Math.floor(Date.now()/1000),expire=3600,salt=Math.floor(Math.random()*99999998)+1;
 let signing=await hmac(u32(issue),enc.encode(cert)); signing=await hmac(u32(salt),signing);
 const priv=cat(u16(4),...[1,2,3,4].flatMap(k=>[u16(k),u32(expire)]));
 const service=cat(u16(1),priv,pstr(channel),pstr(String(uid)));
 const info=cat(pstr(appId),u32(issue),u32(expire),u32(salt),u16(1),service);
 const signature=await hmac(signing,info); const content=cat(pstr(signature),info);
 const stream=new Blob([content]).stream().pipeThrough(new CompressionStream('deflate'));
 const compressed=new Uint8Array(await new Response(stream).arrayBuffer());
 let bin=''; for(const b of compressed)bin+=String.fromCharCode(b);
 return '007'+btoa(bin);
}
const json=(b,s=200)=>new Response(JSON.stringify(b),{status:s,headers:{"content-type":"application/json; charset=utf-8","cache-control":"no-store"}});
const b64url=s=>{s=s.replace(/-/g,'+').replace(/_/g,'/');while(s.length%4)s+='=';return Uint8Array.from(atob(s),c=>c.charCodeAt(0))};
async function verifyFirebase(req,env){
 const h=req.headers.get('authorization')||''; const token=h.startsWith('Bearer ')?h.slice(7):'';
 if(!token)return null;
 const parts=token.split('.'); if(parts.length!==3)return null;
 const head=JSON.parse(new TextDecoder().decode(b64url(parts[0])));
 const payload=JSON.parse(new TextDecoder().decode(b64url(parts[1])));
 const now=Math.floor(Date.now()/1000);
 if(payload.aud!=='group-afc70'||payload.iss!=='https://securetoken.google.com/group-afc70'||payload.exp<=now||!payload.sub)return null;
 const jwks=await (await fetch('https://www.googleapis.com/service_accounts/v1/jwk/securetoken@system.gserviceaccount.com')).json();
 const jwk=jwks.keys.find(k=>k.kid===head.kid); if(!jwk)return null;
 const key=await crypto.subtle.importKey('jwk',jwk,{name:'RSASSA-PKCS1-v1_5',hash:'SHA-256'},false,['verify']);
 const ok=await crypto.subtle.verify('RSASSA-PKCS1-v1_5',key,b64url(parts[2]),new TextEncoder().encode(parts[0]+'.'+parts[1]));
 return ok?payload:null;
}
async function requireUser(req,env){const u=await verifyFirebase(req,env);if(!u)throw new Response('Unauthorized',{status:401});return u}
async function telegram(env,text){
 if(!env.TELEGRAM_BOT_TOKEN||!env.TELEGRAM_STORAGE_CHANNEL_ID)return false;
 const r=await fetch(`https://api.telegram.org/bot${env.TELEGRAM_BOT_TOKEN}/sendMessage`,{method:'POST',headers:{'content-type':'application/json'},body:JSON.stringify({chat_id:env.TELEGRAM_STORAGE_CHANNEL_ID,text,disable_web_page_preview:false})});
 return r.ok;
}
export default {async fetch(req,env){
 const url=new URL(req.url);
 try{
  if(url.pathname==='/health')return json({ok:true,service:'sweet-gathering-backend',supabase:!!env.SUPABASE_SECRET_KEY,agora:!!env.AGORA_APP_CERTIFICATE,telegram:!!(env.TELEGRAM_BOT_TOKEN&&env.TELEGRAM_STORAGE_CHANNEL_ID)});
  if(url.pathname==='/media/upload'&&req.method==='POST'){
   const user=await requireUser(req,env);
   const folder=url.searchParams.get('folder')||'posts'; const ext=(url.searchParams.get('ext')||'jpg').toLowerCase();
   if(!['posts','profiles'].includes(folder)||!['jpg','jpeg','png','webp'].includes(ext))return json({error:'Invalid upload'},400);
   const bytes=await req.arrayBuffer(); if(bytes.byteLength===0||bytes.byteLength>10485760)return json({error:'Invalid size'},400);
   const path=`${folder}/${user.sub}/${Date.now()}.${ext}`;
   const bucket=env.SUPABASE_MEDIA_BUCKET||'sweet-gathering-media';
   const r=await fetch(`${env.SUPABASE_URL}/storage/v1/object/${bucket}/${path}`,{method:'POST',headers:{apikey:env.SUPABASE_SECRET_KEY,authorization:`Bearer ${env.SUPABASE_SECRET_KEY}`,'content-type':ext==='png'?'image/png':ext==='webp'?'image/webp':'image/jpeg','x-upsert':'false'},body:bytes});
   if(!r.ok)return json({error:'Upload failed'},502);
   const publicUrl=`${env.SUPABASE_URL}/storage/v1/object/public/${bucket}/${path}`;
   await telegram(env,`اللمة الحلوة — نسخة وسائط\n${publicUrl}`);
   return json({url:publicUrl,path});
  }
  if(url.pathname==='/agora/token'&&req.method==='POST'){
   const user=await requireUser(req,env); const {channel,uid}=await req.json();
   if(!channel||!uid)return json({error:'channel and uid required'},400);
   const room=await (await fetch(`https://group-afc70-default-rtdb.firebaseio.com/voiceRooms/${encodeURIComponent(channel)}.json`)).json();
   const participants=room?.participants||{};
   if(!participants[user.sub]||Object.keys(participants).length>10)return json({error:'Not a room participant'},403);
   const expire=Math.floor(Date.now()/1000)+3600;
   const token=await agoraToken(env.AGORA_APP_ID,env.AGORA_APP_CERTIFICATE,channel,Number(uid));
   return json({token,expiresAt:expire});
  }
  if(url.pathname==='/telegram/notify'&&req.method==='POST'){
   const user=await requireUser(req,env); const {type,title}=await req.json();
   if(!['post','publisher_request'].includes(type))return json({error:'Invalid type'},400);
   const sent=await telegram(env,`اللمة الحلوة — ${type==='post'?'منشور جديد بانتظار المراجعة':'طلب ناشر جديد'}\n${String(title||'').slice(0,300)}\nالمستخدم: ${user.sub}`);
   return json({ok:true,telegram:sent});
  }
  return json({error:'Not found'},404);
 }catch(e){if(e instanceof Response)return e;return json({error:'Backend error'},500)}
}};
