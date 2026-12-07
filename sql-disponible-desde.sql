-- "Disponible desde": un producto puede cargarse antes y aparecer solo en la fecha elegida
-- (hora de Argentina). Correr UNA vez en Supabase > SQL Editor.
alter table productos_catalogo add column if not exists disponible_desde date;

-- El público (clientes, sin login) solo ve productos ya disponibles.
-- El admin (logueado) ve todo, incluso lo que todavía no se publicó.
drop policy if exists "Lectura publica de productos" on productos_catalogo;
drop policy if exists "Lectura publica disponibles" on productos_catalogo;
create policy "Lectura publica disponibles" on productos_catalogo
  for select to anon
  using (disponible_desde is null or disponible_desde <= (now() at time zone 'America/Argentina/Buenos_Aires')::date);
