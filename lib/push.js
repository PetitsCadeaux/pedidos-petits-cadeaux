// Avisos push a los celulares/compus de quien active los avisos en el panel.
// Las suscripciones viven en la tabla push_suscripciones (ver sql-push.sql).
// Variables de entorno en Vercel: VAPID_PUBLIC_KEY y VAPID_PRIVATE_KEY.
import webpush from "web-push";
import { sbHeaders } from "./admin-auth.js";

const SUPABASE_URL = "https://stkfdzqwcnzievrmivaj.supabase.co";

// payload: { title, body, url }. Nunca tira error: devuelve {ok, enviados, error?}.
export async function enviarPush(payload) {
  try {
    const pub = process.env.VAPID_PUBLIC_KEY;
    const priv = process.env.VAPID_PRIVATE_KEY;
    if (!pub || !priv) return { ok: false, error: "Faltan VAPID_PUBLIC_KEY / VAPID_PRIVATE_KEY en Vercel" };
    webpush.setVapidDetails("https://pedidos-petits-cadeaux.vercel.app", pub, priv);

    const r = await fetch(SUPABASE_URL + "/rest/v1/push_suscripciones?select=endpoint,p256dh,auth", { headers: sbHeaders() });
    if (!r.ok) return { ok: false, error: "No se pudo leer push_suscripciones (¿corriste sql-push.sql?)" };
    const subs = await r.json();
    if (!subs.length) return { ok: true, enviados: 0 };

    const texto = JSON.stringify(payload);
    let enviados = 0;
    await Promise.all(subs.map(async (s) => {
      try {
        await webpush.sendNotification({ endpoint: s.endpoint, keys: { p256dh: s.p256dh, auth: s.auth } }, texto, { TTL: 86400, urgency: "high" });
        enviados++;
      } catch (e) {
        // 404/410: el dispositivo ya no recibe avisos -> lo sacamos de la lista
        if (e && (e.statusCode === 404 || e.statusCode === 410)) {
          await fetch(SUPABASE_URL + "/rest/v1/push_suscripciones?endpoint=eq." + encodeURIComponent(s.endpoint), { method: "DELETE", headers: sbHeaders() }).catch(() => {});
        }
      }
    }));
    return { ok: true, enviados };
  } catch (e) {
    return { ok: false, error: e.message || "Error enviando push" };
  }
}
