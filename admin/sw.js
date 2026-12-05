// Service worker del panel admin: recibe los avisos push (pedido nuevo).
self.addEventListener("install", () => self.skipWaiting());
self.addEventListener("activate", (e) => e.waitUntil(self.clients.claim()));

self.addEventListener("push", (event) => {
  let d = {};
  try { d = event.data ? event.data.json() : {}; } catch (e) { d = { title: "Pedido nuevo", body: event.data ? event.data.text() : "" }; }
  event.waitUntil(self.registration.showNotification(d.title || "Petits Cadeaux", {
    body: d.body || "",
    icon: "icon-admin-192.png",
    badge: "icon-admin-192.png",
    data: { url: d.url || "/admin/admin.html" },
    vibrate: [200, 100, 200]
  }));
});

self.addEventListener("notificationclick", (event) => {
  event.notification.close();
  const url = (event.notification.data && event.notification.data.url) || "/admin/admin.html";
  event.waitUntil(self.clients.matchAll({ type: "window", includeUncontrolled: true }).then((cl) => {
    for (const c of cl) { if (c.url.indexOf("/admin/") !== -1 && "focus" in c) return c.focus(); }
    return self.clients.openWindow(url);
  }));
});
