// Lógica de cobranza de clientes compartida entre "Cuenta corriente" y "Hoy"
// (así los dos muestran siempre los mismos números y el mismo texto de WhatsApp).
window.Cobr=(function(){
 const r2=n=>Math.round((Number(n)+Number.EPSILON)*100)/100;
 const money=n=>new Intl.NumberFormat("es-AR",{style:"currency",currency:"ARS",minimumFractionDigits:0,maximumFractionDigits:2}).format(n||0);
 const fecha=iso=>new Date(iso).toLocaleDateString("es-AR",{day:"2-digit",month:"2-digit",year:"numeric"});
 const pedidoCobrado=o=>["Efectivo","Transferencia","Mercado Pago"].includes(o.cobro)||(o.estado_pago==="Mercado Pago"&&!!o.pagado);
 // Lo que falta cobrar de un pedido (0 si ya figura cobrado)
 const faltaCobrar=o=>{
  if(o.total==null||pedidoCobrado(o))return 0;
  return Math.max(0,r2(o.total-(Number(o.cobrado_monto)||0)));
 };
 // Lo cobrado de un pedido por fuera de las cobranzas registradas (marcado Efectivo/Transferencia/MP): total menos lo imputado por cobranzas
 const cobradoDirecto=(o,links)=>{
  if(o.total==null||!pedidoCobrado(o))return 0;
  const imp=(links||[]).filter(l=>l.pedido_id===o.id).reduce((s,l)=>s+(Number(l.monto)||0),0);
  return Math.max(0,r2(o.total-imp));
 };
 // Total cobrado de un cliente (lo que se resta a lo facturado). Suma: cobranzas con medio + lo cobrado directo en pedidos.
 // Las cobranzas viejas (sin medio) se asumen ya reflejadas en los pedidos marcados cobrados: se toma el mayor de los dos.
 const esSaldoHR=p=>p.referencia==="SALDO-HR"; // cobranza aplicada a saldos anteriores
 function haberCliente(pedidos,pagos,links){
  const conMedio=(pagos||[]).filter(p=>p.medio&&!esSaldoHR(p)).reduce((s,p)=>s+(Number(p.monto)||0),0);
  const fijos=(pagos||[]).filter(esSaldoHR).reduce((s,p)=>s+(Number(p.monto)||0),0);
  const viejas=(pagos||[]).filter(p=>!p.medio&&!esSaldoHR(p)).reduce((s,p)=>s+(Number(p.monto)||0),0);
  const directo=(pedidos||[]).reduce((s,o)=>s+cobradoDirecto(o,links),0);
  return r2(conMedio+fijos+Math.max(viejas,directo));
 }
 // Saldos anteriores que siguen pendientes: las cobranzas SALDO-HR se descuentan del saldo más viejo al más nuevo
 function saldosPendientes(c){
  let pagado=(c.pagos||[]).filter(esSaldoHR).reduce((s,p)=>s+(Number(p.monto)||0),0);
  return (c.saldos||[]).filter(x=>(Number(x.monto)||0)>0.005).slice()
   .sort((a,b)=>String(a.fecha).localeCompare(String(b.fecha))||(a.id||0)-(b.id||0))
   .map(x=>{const m=Number(x.monto)||0,usa=Math.min(pagado,m);pagado=r2(pagado-usa);return {...x,pendiente:r2(m-usa)}})
   .filter(x=>x.pendiente>0.005);
 }
 // Forma de pago acordada de un pedido pendiente (para el mensaje de deuda)
 const acuerdoPago=o=>{
  if(o.cobro==="Transf. pendiente"){const f=o.cobro_fecha?new Date(o.cobro_fecha).toLocaleDateString("es-AR",{day:"2-digit",month:"2-digit",year:"numeric",timeZone:"America/Argentina/Buenos_Aires"}):"";return " · Acordó transferencia"+(f?" para el "+f:"")}
  if(o.cobro==="Demorado")return " · Pago demorado";
  return "";
 };
 // Nombre a mostrar de la nota de un saldo anterior
 const notaSaldo=n=>String(n||"").replace(/^\s*cuaderno/i,"Remito manual").replace(/^\s*hoja de ruta(?!\s*manual)/i,"Hoja de ruta manual");
 // Reparte lo aplicado (saldos anteriores + pedidos) entre varios pagos, en orden: cada pago cubre primero saldos y después pedidos.
 // lineas=[{monto,medio,ref}], sal=monto a saldos, items=[{pedido_id,monto}]. Devuelve, por pago, {sal, items, resto}.
 function distribuirPagos(lineas,sal,items){
  let sRem=r2(sal);const q=items.map(x=>({...x}));
  const out=lineas.map(l=>{
   let avail=r2(l.monto);const salI=Math.min(avail,sRem);sRem=r2(sRem-salI);avail=r2(avail-salI);
   const its=[];
   while(avail>0.004&&q.length){
    const take=Math.min(avail,q[0].monto);
    its.push({pedido_id:q[0].pedido_id,monto:r2(take)});
    q[0].monto=r2(q[0].monto-take);avail=r2(avail-take);
    if(q[0].monto<0.005)q.shift();
   }
   return {...l,sal:r2(salI),items:its,resto:r2(l.monto-salI)};
  });
  // lo que quede (se cubre con saldo a favor previo) va en el último pago
  if(q.length&&out.length){const last=out[out.length-1];q.forEach(x=>{if(x.monto>0.004)last.items.push({pedido_id:x.pedido_id,monto:r2(x.monto)})})}
  return out;
 }
 // Pedidos del cliente con algo por cobrar, del más antiguo al más nuevo
 const pedidosPorCobrar=c=>c.pedidos.filter(o=>faltaCobrar(o)>0.005).sort((a,b)=>new Date(a.created_at)-new Date(b.created_at)||a.id-b.id);
 function waNumero(t){
  let d=String(t||"").replace(/\D/g,"").replace(/^0+/,"");
  if(!d)return"";
  if(d.startsWith("54")){if(!d.startsWith("549")&&d.length===12)d="549"+d.slice(2);return d}
  if(d.length===10)return"549"+d;
  return d;
 }
 // Texto de WhatsApp con TODO lo adeudado. c = {comercios, pedidos, saldos, saldo}
 function textoRecordatorio(c){
  const nombre=(c.comercios[0]||"").trim();
  const varios=c.comercios.length>1;
  const dia=v=>String(v||"").slice(0,10);
  const lineas=pedidosPorCobrar(c).map(o=>({f:dia(o.created_at),m:faltaCobrar(o),pre:"Pedido ",t:varios?" "+(o.comercio||""):"",x:acuerdoPago(o)}));
  // Saldos anteriores: uno por día (lo ya cobrado con cobranzas a saldos se descuenta del más viejo).
  // Si todavía sobra (cobranzas viejas sin detalle), se descuentan también los más viejos.
  const saldos=saldosPendientes(c).map(x=>({fecha:x.fecha,monto:x.pendiente}));
  const totalLista=r2(lineas.reduce((s,x)=>s+x.m,0)+saldos.reduce((s,x)=>s+x.monto,0));
  let exceso=r2(totalLista-(c.saldo||0));
  const vivos=[];
  saldos.forEach(x=>{if(exceso>0.5&&x.monto<=exceso+0.5){exceso=r2(exceso-x.monto)}else vivos.push(x)});
  vivos.forEach(x=>lineas.push({f:dia(x.fecha),m:x.monto,pre:"",t:"",x:""}));
  lineas.sort((a,b)=>a.f.localeCompare(b.f));
  const fmt=f=>{const p=f.split("-");return p.length===3?p[2]+"/"+p[1]+"/"+p[0]:f};
  let txt=lineas.map(x=>"• "+(x.pre||"")+fmt(x.f)+x.t+" – "+money(x.m)+(x.x||"")).join("\n");
  if(exceso>0.5)txt+=(txt?"\n":"")+"• Pagos a cuenta – -"+money(exceso);
  return "Hola"+(nombre?" "+nombre:"")+", ¿cómo estás?\n"
   +"Te escribimos de Petits Cadeaux para pasarte el detalle de tu cuenta:\n\n"+(txt?txt+"\n":"")
   +"\n*Total pendiente: "+money(c.saldo)+"*\n\n"
   +"Cuando puedas, ¿nos avisás cuándo te queda cómodo abonarlo? Si ya pagaste, enviános el comprobante así registramos el pago correctamente.\n"
   +"¡Muchas gracias por tu compra y por elegirnos!";
 }
 async function copiarTexto(t){
  try{await navigator.clipboard.writeText(t);return true}catch(e){
   const ta=document.createElement("textarea");ta.value=t;ta.style.position="fixed";ta.style.opacity="0";document.body.appendChild(ta);ta.select();
   let ok=false;try{ok=document.execCommand("copy")}catch(e){}ta.remove();return ok;
  }
 }
 // Abre WhatsApp con el texto; si es larguísimo para el link, lo copia para pegarlo en el chat.
 function abrirWA(num,msg){
  const url="https://wa.me/"+num+"?text="+encodeURIComponent(msg);
  if(url.length>7000){
   copiarTexto(msg).then(()=>{alert("El detalle es largo: lo copié. Pegalo en el chat de WhatsApp (se abre ahora).");window.open("https://wa.me/"+num,"_blank")});
   return;
  }
  window.open(url,"_blank");
 }
 return {distribuirPagos,saldosPendientes,esSaldoHR,acuerdoPago,notaSaldo,r2,money,pedidoCobrado,faltaCobrar,cobradoDirecto,haberCliente,pedidosPorCobrar,waNumero,textoRecordatorio,copiarTexto,abrirWA};
})();
