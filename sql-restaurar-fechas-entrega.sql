-- RESTAURAR FECHAS DE ENTREGA (correr en este orden, de a un bloque)

-- 0) COPIA DE SEGURIDAD (si algo sale mal, se puede volver atrás)
create table if not exists backup_fechas_entrega_20261210 as
  select id, fecha_entrega from pedidos_distribuidora;

-- 1) RESTAURAR los pedidos cuya fecha no coincide con su día de entrega (los de tu lista).
--    fecha original = primer día, desde que se hizo el pedido, que cae en su día de entrega.
with base as (
  select p.id, p.created_at,
         case p.dia_entrega when 'Miércoles' then 3 when 'Viernes' then 5 when 'Sábado' then 6 end as dow_ok
    from pedidos_distribuidora p where p.fecha_entrega is not null
)
update pedidos_distribuidora p
   set fecha_entrega = (select d::date from generate_series((b.created_at at time zone 'America/Argentina/Buenos_Aires')::date,
                                                             (b.created_at at time zone 'America/Argentina/Buenos_Aires')::date + 7, interval '1 day') d
                         where extract(dow from d) = b.dow_ok limit 1)
  from base b
 where b.id = p.id and b.dow_ok is not null and extract(dow from p.fecha_entrega::date) <> b.dow_ok;

-- 2) VISTA PREVIA de los que quedaron mal pero "casualmente" caen en el mismo día de la semana
--    (ej: un viernes pisado por otro viernes): entregados, con fecha 7 días o más después de la original.
with base as (
  select p.id, p.comercio, p.dia_entrega, p.fecha_entrega, p.estado_entrega, p.created_at,
         case p.dia_entrega when 'Miércoles' then 3 when 'Viernes' then 5 when 'Sábado' then 6 end as dow_ok
    from pedidos_distribuidora p where p.fecha_entrega is not null
), calc as (
  select b.*, (select d::date from generate_series((b.created_at at time zone 'America/Argentina/Buenos_Aires')::date,
                                                   (b.created_at at time zone 'America/Argentina/Buenos_Aires')::date + 7, interval '1 day') d
                where extract(dow from d) = b.dow_ok limit 1) as fecha_original
    from base b where b.dow_ok is not null
)
select id, comercio, dia_entrega, fecha_entrega as fecha_actual, fecha_original, created_at
  from calc
 where estado_entrega = 'Entregado' and fecha_entrega::date >= fecha_original + 7
 order by id desc;

-- 3) Si la vista previa del paso 2 está bien, descomentá y corré esto:
-- with base as (
--   select p.id, p.created_at, p.estado_entrega,
--          case p.dia_entrega when 'Miércoles' then 3 when 'Viernes' then 5 when 'Sábado' then 6 end as dow_ok
--     from pedidos_distribuidora p where p.fecha_entrega is not null
-- ), calc as (
--   select b.*, (select d::date from generate_series((b.created_at at time zone 'America/Argentina/Buenos_Aires')::date,
--                                                    (b.created_at at time zone 'America/Argentina/Buenos_Aires')::date + 7, interval '1 day') d
--                 where extract(dow from d) = b.dow_ok limit 1) as fecha_original
--     from base b where b.dow_ok is not null
-- )
-- update pedidos_distribuidora p set fecha_entrega = c.fecha_original
--   from calc c
--  where c.id = p.id and c.estado_entrega = 'Entregado' and p.fecha_entrega::date >= c.fecha_original + 7;
