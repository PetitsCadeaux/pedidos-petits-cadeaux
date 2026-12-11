-- 1) ¿Hay algún trigger en la tabla que toque fecha_entrega? (pasame el resultado)
select tgname, pg_get_triggerdef(oid) as definicion
  from pg_trigger
 where tgrelid = 'pedidos_distribuidora'::regclass and not tgisinternal;

-- 2) VISTA PREVIA: pedidos cuya fecha_entrega NO coincide con su día de entrega (Miércoles/Viernes/Sábado).
--    "fecha_original" = primer día desde que se hizo el pedido que cae en ese día de la semana.
with base as (
  select p.id, p.comercio, p.dia_entrega, p.fecha_entrega, p.created_at,
         case p.dia_entrega when 'Miércoles' then 3 when 'Viernes' then 5 when 'Sábado' then 6 end as dow_ok
    from pedidos_distribuidora p
   where p.fecha_entrega is not null
)
select b.id, b.comercio, b.dia_entrega, b.fecha_entrega as fecha_actual,
       (select d::date from generate_series((b.created_at at time zone 'America/Argentina/Buenos_Aires')::date,
                                            (b.created_at at time zone 'America/Argentina/Buenos_Aires')::date + 7, interval '1 day') d
         where extract(dow from d) = b.dow_ok limit 1) as fecha_original,
       b.created_at
  from base b
 where b.dow_ok is not null and extract(dow from b.fecha_entrega::date) <> b.dow_ok
 order by b.id desc;

-- 3) Si la vista previa está bien, restaurá (corré SOLO esto después de revisar):
-- with base as (
--   select p.id, case p.dia_entrega when 'Miércoles' then 3 when 'Viernes' then 5 when 'Sábado' then 6 end as dow_ok, p.created_at
--     from pedidos_distribuidora p where p.fecha_entrega is not null
-- )
-- update pedidos_distribuidora p
--    set fecha_entrega = (select d::date from generate_series((b.created_at at time zone 'America/Argentina/Buenos_Aires')::date,
--                                                              (b.created_at at time zone 'America/Argentina/Buenos_Aires')::date + 7, interval '1 day') d
--                          where extract(dow from d) = b.dow_ok limit 1)
--   from base b
--  where b.id = p.id and b.dow_ok is not null and extract(dow from p.fecha_entrega::date) <> b.dow_ok;
