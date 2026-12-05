// Botón "Activar avisos de pedidos" (notificaciones push). Se carga desde menu.js.
(function(){
 const URL_BASE="https://stkfdzqwcnzievrmivaj.supabase.co";
 const KEY="eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InN0a2ZkenF3Y256aWV2cm1pdmFqIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODg4ODM4MzIsImV4cCI6MjEwNDQ1OTgzMn0.rMlhM8TBZhtwroF3lOwRBB8LOyRplPgZQnsUWtjptsM";
 const VAPID_PUBLIC="BHO43-T1OKSGOOs-lsQoLI53guuy8PsYA7neqJRmD71THsf_vXMWVUqbRbV2Lkuu1TLWupPP_ZdjoxMmuJraB10";
 const sesion=()=>{try{return JSON.parse(localStorage.getItem("admin_session")||"null")}catch(e){return null}};
 const hdr=s=>({"apikey":KEY,"Authorization":"Bearer "+s.access_token,"Content-Type":"application/json"});
 const b64=v=>{const p="=".repeat((4-v.length%4)%4),b=(v+p).replace(/-/g,"+").replace(/_/g,"/"),r=atob(b);return Uint8Array.from([...r].map(c=>c.charCodeAt(0)))};
 if(!sesion())return;

 const st=document.createElement("style");
 st.textContent=".avisos-btn{position:fixed;right:14px;bottom:14px;z-index:40;padding:10px 14px;border-radius:999px;border:1px solid #ead9e8;background:#fff;color:#542477;font:700 13px Inter,Arial,sans-serif;box-shadow:0 6px 18px rgba(84,36,119,.2);cursor:pointer}.avisos-btn.on{background:#ecfaf4;color:#176044;border-color:#bfe8d4}@media print{.avisos-btn{display:none}}";
 document.head.appendChild(st);
 const btn=document.createElement("button");btn.className="avisos-btn";btn.type="button";
 document.body.appendChild(btn);

 const soporta=()=>("serviceWorker" in navigator)&&("PushManager" in window)&&("Notification" in window);
 async function suscripcion(){
  if(!soporta())return null;
  const reg=await navigator.serviceWorker.getRegistration();
  return reg?await reg.pushManager.getSubscription():null;
 }
 async function pintar(){
  let sub=null;try{sub=await suscripcion()}catch(e){}
  const on=!!sub&&Notification.permission==="granted";
  btn.classList.toggle("on",on);
  btn.textContent=on?"🔔 Avisos activados":"🔔 Activar avisos de pedidos";
 }
 async function activar(){
  if(!soporta()){
   alert("Este navegador no permite avisos. En iPhone: abrí el panel en Safari, tocá Compartir > 'Agregar a pantalla de inicio' y activá los avisos desde esa app. En Android o computadora usá Chrome.");
   return;
  }
  const perm=await Notification.requestPermission();
  if(perm!=="granted"){alert("Los avisos están bloqueados. Habilitá las notificaciones para este sitio en la configuración del navegador.");return}
  const reg=await navigator.serviceWorker.register("sw.js");
  await navigator.serviceWorker.ready;
  let sub=await reg.pushManager.getSubscription();
  if(!sub)sub=await reg.pushManager.subscribe({userVisibleOnly:true,applicationServerKey:b64(VAPID_PUBLIC)});
  const j=sub.toJSON(),s=sesion();
  const r=await fetch(URL_BASE+"/rest/v1/push_suscripciones?on_conflict=endpoint",{method:"POST",
   headers:{...hdr(s),"Prefer":"resolution=merge-duplicates,return=minimal"},
   body:JSON.stringify({endpoint:j.endpoint,p256dh:j.keys.p256dh,auth:j.keys.auth,dispositivo:(navigator.userAgent||"").slice(0,140)})});
  if(!r.ok){alert("No se pudo guardar el aviso (¿corriste sql-push.sql?).");return}
  fetch("/api/notificar-pedido",{method:"POST",headers:{"Content-Type":"application/json"},body:JSON.stringify({prueba:true})}).catch(()=>{});
 }
 async function desactivar(){
  const sub=await suscripcion(),s=sesion();
  if(!sub)return;
  const ep=sub.endpoint;await sub.unsubscribe();
  try{await fetch(URL_BASE+"/rest/v1/push_suscripciones?endpoint=eq."+encodeURIComponent(ep),{method:"DELETE",headers:hdr(s)})}catch(e){}
 }
 btn.addEventListener("click",async()=>{
  btn.disabled=true;
  try{
   if(btn.classList.contains("on")){if(confirm("¿Desactivar los avisos en este dispositivo?"))await desactivar()}
   else await activar();
  }catch(e){alert("No se pudo: "+(e.message||e))}
  btn.disabled=false;pintar();
 });
 pintar();
 if(soporta()&&Notification.permission==="granted")navigator.serviceWorker.register("sw.js").catch(()=>{});
})();
