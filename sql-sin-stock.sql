-- SIN STOCK temporal: el producto sigue visible pero con cartel "Sin stock" y no se puede pedir.
alter table productos_catalogo add column if not exists sin_stock boolean not null default false;

-- Árabes y Lomiteros: volver a mostrarlos, marcados sin stock
update productos_catalogo
   set activo = true, sin_stock = true
 where nombre ilike '%rabe%' or nombre ilike '%lomitero%';

-- CUANDO VUELVAN (o desde Admin > Productos con el botón "Hay stock"):
-- update productos_catalogo set sin_stock = false
--  where nombre ilike '%rabe%' or nombre ilike '%lomitero%';
