-- Boom (smash especial): se vende solo por caja cerrada de 48 u. (packs de 4).
-- Las fotos ya están en la app (/fotos-productos/). Seguro de correr más de una vez.

-- 1) Mirá cómo están hoy en mayorista (ya tienen precio, falta la foto):
select id,negocio,nombre,precio,foto,activo from productos_catalogo where nombre ilike '%boom%' order by negocio,nombre;

-- 2) Ponerle foto a los de mayorista (solo si no tienen)
update productos_catalogo set foto='/fotos-productos/boom-xl-x48.jpg'
 where negocio='mayorista' and nombre ilike '%boom%' and nombre ilike '%xl%' and foto is null;
update productos_catalogo set foto='/fotos-productos/boom-regular-x48.jpg'
 where negocio='mayorista' and nombre ilike '%boom%' and nombre not ilike '%xl%' and foto is null;

-- 3) Alta en COMERCIO (por caja de 48)
insert into productos_catalogo (negocio,nombre,categoria,foto,precio,activo)
select v.* from (values
  ('comercio','Boom Regular x48 (caja cerrada)','Hamburguesa','/fotos-productos/boom-regular-x48.jpg',29760::numeric,true),
  ('comercio','Boom XL x48 (caja cerrada)','Hamburguesa','/fotos-productos/boom-xl-x48.jpg',31680::numeric,true)
) as v(negocio,nombre,categoria,foto,precio,activo)
where not exists (select 1 from productos_catalogo p where p.negocio=v.negocio and p.nombre=v.nombre);

select id,negocio,nombre,precio,foto,activo from productos_catalogo where nombre ilike '%boom%' order by negocio,nombre;
