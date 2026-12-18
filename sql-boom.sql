-- Boom (smash especial): caja cerrada de 48 u. (packs de 4). Lista mayorista.
-- Las fotos ya están en la app (/fotos-productos/). Seguro de correr una vez.
insert into productos_catalogo (negocio,nombre,categoria,foto,precio,activo)
select v.* from (values
  ('mayorista','Boom Regular x48 (caja cerrada, packs x4 · 60 gr · 10 cm)','Hamburguesa','/fotos-productos/boom-regular-x48.jpg',29760::numeric,true),
  ('mayorista','Boom XL x48 (caja cerrada, packs x4 · 90 gr · 12 cm)','Hamburguesa','/fotos-productos/boom-xl-x48.jpg',31680::numeric,true)
) as v(negocio,nombre,categoria,foto,precio,activo)
where not exists (select 1 from productos_catalogo p where p.negocio=v.negocio and p.nombre=v.nombre);

select id,negocio,nombre,precio,activo from productos_catalogo where nombre ilike 'Boom%';
