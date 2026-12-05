-- Avisos push (notificaciones) de pedidos nuevos. Correr UNA vez en Supabase > SQL Editor.
create table if not exists push_suscripciones (
  id bigint generated always as identity primary key,
  creado_en timestamptz not null default now(),
  usuario_email text not null default coalesce(auth.jwt() ->> 'email', 'desconocido'),
  endpoint text not null unique,
  p256dh text not null,
  auth text not null,
  dispositivo text
);
alter table push_suscripciones enable row level security;

drop policy if exists "push propias" on push_suscripciones;
create policy "push propias" on push_suscripciones
  for all to authenticated
  using (usuario_email = coalesce(auth.jwt() ->> 'email', ''))
  with check (usuario_email = coalesce(auth.jwt() ->> 'email', ''));
