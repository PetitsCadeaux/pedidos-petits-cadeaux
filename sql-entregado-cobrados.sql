-- OPCIONAL: marca como "Entregado" los pedidos que ya estaban cobrados en efectivo
-- o "Por cobrar · Transferencia" (con remito o factura) y que figuran sin entregar.
-- No toca la fecha de entrega. Primero corré el SELECT para ver cuáles son.
select id, comercio, fecha_entrega, cobro, estado, estado_entrega
  from pedidos_distribuidora
 where cobro in ('Efectivo','Transf. pendiente')
   and coalesce(estado_entrega,'') <> 'Entregado'
   and coalesce(anulado,false) = false
   and (remito_nro is not null or factura_cae is not null)
 order by fecha_entrega desc nulls last, id desc;

-- Si la lista está bien, corré esto:
update pedidos_distribuidora
   set estado = 'Tomado', estado_entrega = 'Entregado'
 where cobro in ('Efectivo','Transf. pendiente')
   and coalesce(estado_entrega,'') <> 'Entregado'
   and coalesce(anulado,false) = false
   and (remito_nro is not null or factura_cae is not null);
