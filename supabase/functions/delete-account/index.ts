import { createClient } from 'npm:@supabase/supabase-js@2.119.2';
// Deploy only to the game's dedicated auth project. Never accept a user ID from callers.
Deno.serve(async (req: Request) => {
 const origin=Deno.env.get('AUTH_WEB_ORIGIN')??'';
 const headers={'Cache-Control':'no-store','Content-Type':'application/json','Access-Control-Allow-Origin':origin,'Access-Control-Allow-Headers':'authorization, apikey, content-type, x-client-info','Access-Control-Allow-Methods':'POST, OPTIONS'};
 const respond=(status:number,data:object)=>new Response(JSON.stringify(data),{status,headers});
 if(req.method==='OPTIONS')return new Response(null,{status:204,headers});
 if(req.method!=='POST')return respond(405,{error:'POST required'});
 const token=req.headers.get('Authorization')?.match(/^Bearer (.+)$/i)?.[1];
 if(!token)return respond(401,{error:'Sign in required'});
 const url=Deno.env.get('SUPABASE_URL'),key=Deno.env.get('SUPABASE_SERVICE_ROLE_KEY');
 if(!url||!key)return respond(503,{error:'Deletion is not configured'});
 const admin=createClient(url,key,{auth:{persistSession:false,autoRefreshToken:false}});
 const {data:{user},error}=await admin.auth.getUser(token);
 if(error||!user)return respond(401,{error:'Session invalid'});
 // Require recent actual authentication, not merely a refreshed long-lived session.
 const signedIn=Date.parse(user.last_sign_in_at??'');
 if(!Number.isFinite(signedIn)||Date.now()-signedIn>10*60*1000)return respond(401,{error:'Sign out and sign in again before deleting'});
 const revoked=await admin.auth.admin.signOut(token,'global');
 if(revoked.error)return respond(503,{error:'Unable to revoke sessions; try signing in again'});
 const deleted=await admin.auth.admin.deleteUser(user.id);
 if(deleted.error)return respond(503,{error:'Deletion not completed; sign in again to retry'});
 return respond(200,{deleted:true});
});
