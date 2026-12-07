-- PAUSAR Árabes y Lomiteros (la panificadora los suspende ~1 semana / 10 días)
-- Los oculta en tienda, comercios y mayorista. NO borra nada.

-- 1) Mirá primero cuáles va a tocar:
select id, negocio, nombre, activo
  from productos_catalogo
 where nombre ilike '%rabe%' or nombre ilike '%lomitero%'
 order by negocio, nombre;

-- 2) Pausar:
update productos_catalogo set activo = false
 where nombre ilike '%rabe%' or nombre ilike '%lomitero%';

-- 3) CUANDO VUELVAN, reactivar (descomentá y ejecutá):
-- update productos_catalogo set activo = true
--  where nombre ilike '%rabe%' or nombre ilike '%lomitero%';
