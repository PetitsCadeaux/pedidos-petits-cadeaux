-- Productos nuevos El Makzal, disponibles desde el viernes 11/12/2026.
-- Se ven desde ya con la leyenda "Disponible a partir del 11/12". Correr UNA vez
-- en Supabase > SQL Editor. Es seguro de volver a correr: no duplica productos.

alter table productos_catalogo add column if not exists disponible_desde date;

drop table if exists nuevos_tmp;
create temporary table nuevos_tmp as
select * from (values
  ('Trigo Inflado Azucarado x 100 grs El Makzal',  'Snacks', '/fotos-productos/makzal-trigo-inflado.jpg',      1430, 1950),
  ('Bolitas de Color x 60 grs El Makzal',          'Snacks', '/fotos-productos/makzal-bolitas-de-color.jpg',    650,  890),
  ('Palitos de Queso x60 grs El Makzal',           'Snacks', '/fotos-productos/makzal-palitos-de-queso.jpg',    650,  890),
  ('Pochoclos Acaramelados x 85 grs El Makzal',    'Snacks', '/fotos-productos/makzal-pochoclos.jpg',          1250, 1690),
  ('Palitos Salados x 200 grs El Makzal',          'Snacks', '/fotos-productos/makzal-palitos-salados.jpg',    1950, 2640),
  ('Garrapiñada x 100 grs El Makzal',              'Snacks', '/fotos-productos/makzal-garrapinada.jpg',         890, 1200)
) as t(nombre, cat, foto, comercio, tienda);

-- Lista 1 (comercio) y Lista 2 (mayorista): mismo precio cargado
insert into productos_catalogo (negocio, nombre, categoria, foto, precio, activo, disponible_desde)
select n.neg, v.nombre, v.cat, v.foto, v.comercio, true, date '2026-12-11'
from nuevos_tmp v cross join (values ('comercio'),('mayorista')) n(neg)
where not exists (select 1 from productos_catalogo c where c.negocio = n.neg and c.nombre = v.nombre);

-- Tienda online: precio x1 (sin descuentos por pack por ahora)
insert into productos_catalogo (negocio, nombre, categoria, foto, tiers, activo, disponible_desde)
select 'tienda', v.nombre, v.cat, v.foto, jsonb_build_array(jsonb_build_object('qty', 1, 'precio', v.tienda)), true, date '2026-12-11'
from nuevos_tmp v
where not exists (select 1 from productos_catalogo c where c.negocio = 'tienda' and c.nombre = v.nombre);

drop table if exists nuevos_tmp;
