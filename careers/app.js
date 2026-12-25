const cfg = window.GWS_CONFIG || {};
const configured = cfg.supabaseUrl && cfg.supabaseAnonKey &&
  !cfg.supabaseUrl.includes("PASTE_") && !cfg.supabaseAnonKey.includes("PASTE_");
const client = configured && window.supabase ? window.supabase.createClient(cfg.supabaseUrl,cfg.supabaseAnonKey) : null;
let mode = "signin";
const $ = id => document.getElementById(id);
$("year").textContent = new Date().getFullYear();

function toast(msg){$("toast").textContent=msg;$("toast").style.display="block";setTimeout(()=>$("toast").style.display="none",3500)}
function openAuth(next="signin"){$("authModal").classList.remove("hidden");setMode(next)}
function closeAuth(){$("authModal").classList.add("hidden")}
function setMode(next){
 mode=next; const signup=mode==="signup";
 $("authTitle").textContent=signup?"Create your GWS profile":"Welcome back";
 $("authHint").textContent=signup?"Register to apply for internships.":"Sign in to your portal account.";
 $("nameWrap").classList.toggle("hidden",!signup);
 $("fullName").required=signup;
 $("password").autocomplete=signup?"new-password":"current-password";
 $("authSubmit").textContent=signup?"Create account":"Login";
 $("signInTab").classList.toggle("active",!signup);$("signUpTab").classList.toggle("active",signup);
 $("authMessage").textContent="";
}
$("loginNav").onclick=()=>openAuth("signin");
$("createAccountTop").onclick=()=>openAuth("signup");
$("createAccountBottom").onclick=()=>openAuth("signup");
$("closeModal").onclick=closeAuth;
$("authModal").addEventListener("click",e=>{if(e.target===$("authModal"))closeAuth()});
$("signInTab").onclick=()=>setMode("signin");$("signUpTab").onclick=()=>setMode("signup");

$("authForm").addEventListener("submit",async e=>{
 e.preventDefault();
 if(!client){$("authMessage").textContent="Portal setup pending: add your Supabase URL and publishable key in config.js, then run the database setup SQL.";return}
 const email=$("email").value.trim(),password=$("password").value;
 $("authSubmit").disabled=true;$("authSubmit").textContent="Please wait…";
 try{
  if(mode==="signup"){
   const full_name=$("fullName").value.trim();
   const {data,error}=await client.auth.signUp({email,password,options:{data:{full_name}}});
   if(error)throw error;
   $("authMessage").textContent=data.session?"Account created. You can now sign in.":"Account created. Check your email to confirm, then log in.";
  }else{
   const {error}=await client.auth.signInWithPassword({email,password});if(error)throw error;
   closeAuth();toast("Signed in. Dashboard module is the next build step.");
  }
 }catch(err){$("authMessage").textContent=err.message||"Something went wrong."}
 finally{$("authSubmit").disabled=false;$("authSubmit").textContent=mode==="signup"?"Create account":"Login"}
});

async function loadJobs(){
 if(!client){$("jobs").innerHTML='<div class="empty">Live internship listings will appear here after Supabase is connected. The portal interface is ready for configuration.</div>';return}
 const {data,error}=await client.from("jobs").select("id,title,department,work_mode,duration,description").eq("is_active",true).order("created_at",{ascending:false});
 if(error){$("jobs").innerHTML='<div class="empty">Could not load openings. Please try again later.</div>';return}
 if(!data.length){$("jobs").innerHTML='<div class="empty">No active openings at the moment. Please check again soon.</div>';return}
 $("jobs").innerHTML=data.map(j=>`<article class="job"><span class="job-tag">${escapeHtml(j.department||"Internship")}</span><h3>${escapeHtml(j.title)}</h3><p>${escapeHtml(j.description||"Learn and contribute with the GWS team.")}</p><div class="job-meta">${escapeHtml(j.work_mode||"To be confirmed")} · ${escapeHtml(j.duration||"Duration to be confirmed")}</div><button class="btn btn-primary apply" data-id="${j.id}">Apply now</button></article>`).join("");
 document.querySelectorAll(".apply").forEach(b=>b.onclick=()=>apply(b.dataset.id));
}
function escapeHtml(s){return String(s??"").replace(/[&<>"']/g,c=>({"&":"&amp;","<":"&lt;",">":"&gt;",'"':"&quot;","'":"&#39;"}[c]))}
async function apply(jobId){
 if(!client){openAuth("signup");return}
 const {data:{user}}=await client.auth.getUser();
 if(!user){openAuth("signin");return}
 const {error}=await client.from("applications").insert({job_id:jobId,candidate_id:user.id});
 if(error){toast(error.code==="23505"?"You have already applied for this role.":error.message);return}
 toast("Application submitted successfully.");
}
loadJobs();
