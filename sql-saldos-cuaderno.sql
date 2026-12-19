-- CARGA DE SALDOS ANTERIORES DEL CUADERNO (74 renglones, año 2026)
-- Cada saldo queda con la nota "Cuaderno" para que los encuentres y puedas modificarlos o borrarlos
-- desde Cuenta corriente (la X al lado de cada saldo).
-- No duplica: salta cualquier saldo que ya exista para ese domicilio con la misma fecha y el mismo monto.
-- Pendiente de confirmar (NO incluido acá): Bonpland 800 del 04/04 por $75.150 (¿"NO"?).

-- PASO 1: corré SOLO este bloque primero y revisá que cada cuaderno apunte al domicilio correcto.
with datos(clave,patron,fecha,monto) as (values
  ('CUENCA 3602','%cuenca%3602%','2026-05-02',33600),
  ('CUENCA 3602','%cuenca%3602%','2026-05-15',33600),
  ('CUENCA 3602','%cuenca%3602%','2026-05-22',28000),
  ('CUENCA 3602','%cuenca%3602%','2026-05-29',28000),
  ('CUENCA 3602','%cuenca%3602%','2026-06-10',43350),
  ('LOLA MORA 420','%lola%mora%420%','2026-04-22',57700),
  ('LOLA MORA 420','%lola%mora%420%','2026-06-02',60000),
  ('LOLA MORA 420','%lola%mora%420%','2026-07-02',60000),
  ('LOLA MORA 420','%lola%mora%420%','2026-08-05',60000),
  ('LOLA MORA 420','%lola%mora%420%','2026-09-02',60000),
  ('CASEROS 2420','%caseros%2420%','2026-05-02',35220),
  ('CASEROS 2420','%caseros%2420%','2026-05-08',33420),
  ('CASEROS 2420','%caseros%2420%','2026-05-15',40440),
  ('CASEROS 2420','%caseros%2420%','2026-05-22',22960),
  ('CASEROS 2420','%caseros%2420%','2026-05-29',63390),
  ('CASEROS 2420','%caseros%2420%','2026-06-12',46850),
  ('CASEROS 2420','%caseros%2420%','2026-06-19',42750),
  ('CASEROS 2420','%caseros%2420%','2026-06-26',27490),
  ('CASEROS 2420','%caseros%2420%','2026-07-02',23200),
  ('CASEROS 2420','%caseros%2420%','2026-07-03',24850),
  ('CASEROS 2420','%caseros%2420%','2026-07-11',28630),
  ('CASEROS 2420','%caseros%2420%','2026-07-17',31780),
  ('CASEROS 2420','%caseros%2420%','2026-07-31',38050),
  ('CASEROS 2420','%caseros%2420%','2026-08-07',36230),
  ('CASEROS 2420','%caseros%2420%','2026-08-14',32120),
  ('CASEROS 2420','%caseros%2420%','2026-08-28',38350),
  ('CASEROS 2420','%caseros%2420%','2026-09-04',27680),
  ('CASEROS 2420','%caseros%2420%','2026-09-10',33980),
  ('PACHE DE MELO 1887','%pache%melo%1887%','2026-03-27',50340),
  ('PACHE DE MELO 1887','%pache%melo%1887%','2026-04-10',48540),
  ('PACHE DE MELO 1887','%pache%melo%1887%','2026-04-17',51650),
  ('PACHE DE MELO 1887','%pache%melo%1887%','2026-05-02',61790),
  ('PACHE DE MELO 1887','%pache%melo%1887%','2026-05-15',58800),
  ('PACHE DE MELO 1887','%pache%melo%1887%','2026-06-05',69800),
  ('PACHE DE MELO 1887','%pache%melo%1887%','2026-06-19',78050),
  ('PACHE DE MELO 1887','%pache%melo%1887%','2026-06-26',24250),
  ('PACHE DE MELO 1887','%pache%melo%1887%','2026-07-11',50100),
  ('PACHE DE MELO 1887','%pache%melo%1887%','2026-08-14',72910),
  ('PACHE DE MELO 1887','%pache%melo%1887%','2026-08-21',31000),
  ('PACHE DE MELO 1887','%pache%melo%1887%','2026-09-04',49400),
  ('JOAQUIN V GONZALEZ','%joaqu_n%gonz_lez%','2026-03-27',86550),
  ('JOAQUIN V GONZALEZ','%joaqu_n%gonz_lez%','2026-04-04',86550),
  ('JOAQUIN V GONZALEZ','%joaqu_n%gonz_lez%','2026-05-02',57700),
  ('JOAQUIN V GONZALEZ','%joaqu_n%gonz_lez%','2026-05-15',57700),
  ('JOAQUIN V GONZALEZ','%joaqu_n%gonz_lez%','2026-05-29',57700),
  ('JOAQUIN V GONZALEZ','%joaqu_n%gonz_lez%','2026-06-05',57700),
  ('JOAQUIN V GONZALEZ','%joaqu_n%gonz_lez%','2026-06-12',30000),
  ('JOAQUIN V GONZALEZ','%joaqu_n%gonz_lez%','2026-06-17',60000),
  ('JOAQUIN V GONZALEZ','%joaqu_n%gonz_lez%','2026-06-19',41400),
  ('JOAQUIN V GONZALEZ','%joaqu_n%gonz_lez%','2026-06-26',70200),
  ('JOAQUIN V GONZALEZ','%joaqu_n%gonz_lez%','2026-07-02',49240),
  ('JOAQUIN V GONZALEZ','%joaqu_n%gonz_lez%','2026-07-11',60000),
  ('JOAQUIN V GONZALEZ','%joaqu_n%gonz_lez%','2026-07-17',60000),
  ('JOAQUIN V GONZALEZ','%joaqu_n%gonz_lez%','2026-07-24',60000),
  ('JOAQUIN V GONZALEZ','%joaqu_n%gonz_lez%','2026-07-31',60000),
  ('JOAQUIN V GONZALEZ','%joaqu_n%gonz_lez%','2026-08-07',60000),
  ('JOAQUIN V GONZALEZ','%joaqu_n%gonz_lez%','2026-08-14',60000),
  ('JOAQUIN V GONZALEZ','%joaqu_n%gonz_lez%','2026-08-21',60000),
  ('JOAQUIN V GONZALEZ','%joaqu_n%gonz_lez%','2026-08-28',60000),
  ('JOAQUIN V GONZALEZ','%joaqu_n%gonz_lez%','2026-09-04',60000),
  ('BONPLAND 800','%bonpland%800%','2026-04-10',94420),
  ('BONPLAND 800','%bonpland%800%','2026-04-15',61440),
  ('BONPLAND 800','%bonpland%800%','2026-04-22',62300),
  ('BONPLAND 800','%bonpland%800%','2026-04-29',46380),
  ('BONPLAND 800','%bonpland%800%','2026-05-06',54760),
  ('BONPLAND 800','%bonpland%800%','2026-05-13',50100),
  ('BONPLAND 800','%bonpland%800%','2026-05-20',38790),
  ('BONPLAND 800','%bonpland%800%','2026-05-27',42560),
  ('BONPLAND 800','%bonpland%800%','2026-06-10',44160),
  ('BONPLAND 800','%bonpland%800%','2026-06-17',57760),
  ('BONPLAND 800','%bonpland%800%','2026-06-24',50960),
  ('BONPLAND 800','%bonpland%800%','2026-07-02',54360),
  ('BONPLAND 800','%bonpland%800%','2026-07-08',49760),
  ('BONPLAND 800','%bonpland%800%','2026-07-22',44160)
), dom as (
  select d.clave,
         (select coalesce(u.destino,p.domicilio)
            from pedidos_distribuidora p left join clientes_unificados u on u.origen=p.domicilio
           where p.domicilio ilike d.patron
           group by coalesce(u.destino,p.domicilio)
           order by count(*) desc limit 1) as domicilio
    from (select distinct clave,patron from datos) d
)
select dom.clave as cuaderno, dom.domicilio as domicilio_en_el_sistema,
       count(*) as renglones,
       count(*) filter (where exists (select 1 from saldos_iniciales s
                         where coalesce((select u.destino from clientes_unificados u where u.origen=s.domicilio),s.domicilio)=dom.domicilio
                           and s.fecha::text=d.fecha and s.monto::numeric=d.monto)) as ya_cargados
  from datos d join dom using (clave)
 group by dom.clave, dom.domicilio order by 1;

-- PASO 2: si el paso 1 está bien (ningún domicilio vacío), corré este bloque para cargar.
-- (copiá desde "with datos" hasta el final)
with datos(clave,patron,fecha,monto) as (values
  ('CUENCA 3602','%cuenca%3602%','2026-05-02',33600),
  ('CUENCA 3602','%cuenca%3602%','2026-05-15',33600),
  ('CUENCA 3602','%cuenca%3602%','2026-05-22',28000),
  ('CUENCA 3602','%cuenca%3602%','2026-05-29',28000),
  ('CUENCA 3602','%cuenca%3602%','2026-06-10',43350),
  ('LOLA MORA 420','%lola%mora%420%','2026-04-22',57700),
  ('LOLA MORA 420','%lola%mora%420%','2026-06-02',60000),
  ('LOLA MORA 420','%lola%mora%420%','2026-07-02',60000),
  ('LOLA MORA 420','%lola%mora%420%','2026-08-05',60000),
  ('LOLA MORA 420','%lola%mora%420%','2026-09-02',60000),
  ('CASEROS 2420','%caseros%2420%','2026-05-02',35220),
  ('CASEROS 2420','%caseros%2420%','2026-05-08',33420),
  ('CASEROS 2420','%caseros%2420%','2026-05-15',40440),
  ('CASEROS 2420','%caseros%2420%','2026-05-22',22960),
  ('CASEROS 2420','%caseros%2420%','2026-05-29',63390),
  ('CASEROS 2420','%caseros%2420%','2026-06-12',46850),
  ('CASEROS 2420','%caseros%2420%','2026-06-19',42750),
  ('CASEROS 2420','%caseros%2420%','2026-06-26',27490),
  ('CASEROS 2420','%caseros%2420%','2026-07-02',23200),
  ('CASEROS 2420','%caseros%2420%','2026-07-03',24850),
  ('CASEROS 2420','%caseros%2420%','2026-07-11',28630),
  ('CASEROS 2420','%caseros%2420%','2026-07-17',31780),
  ('CASEROS 2420','%caseros%2420%','2026-07-31',38050),
  ('CASEROS 2420','%caseros%2420%','2026-08-07',36230),
  ('CASEROS 2420','%caseros%2420%','2026-08-14',32120),
  ('CASEROS 2420','%caseros%2420%','2026-08-28',38350),
  ('CASEROS 2420','%caseros%2420%','2026-09-04',27680),
  ('CASEROS 2420','%caseros%2420%','2026-09-10',33980),
  ('PACHE DE MELO 1887','%pache%melo%1887%','2026-03-27',50340),
  ('PACHE DE MELO 1887','%pache%melo%1887%','2026-04-10',48540),
  ('PACHE DE MELO 1887','%pache%melo%1887%','2026-04-17',51650),
  ('PACHE DE MELO 1887','%pache%melo%1887%','2026-05-02',61790),
  ('PACHE DE MELO 1887','%pache%melo%1887%','2026-05-15',58800),
  ('PACHE DE MELO 1887','%pache%melo%1887%','2026-06-05',69800),
  ('PACHE DE MELO 1887','%pache%melo%1887%','2026-06-19',78050),
  ('PACHE DE MELO 1887','%pache%melo%1887%','2026-06-26',24250),
  ('PACHE DE MELO 1887','%pache%melo%1887%','2026-07-11',50100),
  ('PACHE DE MELO 1887','%pache%melo%1887%','2026-08-14',72910),
  ('PACHE DE MELO 1887','%pache%melo%1887%','2026-08-21',31000),
  ('PACHE DE MELO 1887','%pache%melo%1887%','2026-09-04',49400),
  ('JOAQUIN V GONZALEZ','%joaqu_n%gonz_lez%','2026-03-27',86550),
  ('JOAQUIN V GONZALEZ','%joaqu_n%gonz_lez%','2026-04-04',86550),
  ('JOAQUIN V GONZALEZ','%joaqu_n%gonz_lez%','2026-05-02',57700),
  ('JOAQUIN V GONZALEZ','%joaqu_n%gonz_lez%','2026-05-15',57700),
  ('JOAQUIN V GONZALEZ','%joaqu_n%gonz_lez%','2026-05-29',57700),
  ('JOAQUIN V GONZALEZ','%joaqu_n%gonz_lez%','2026-06-05',57700),
  ('JOAQUIN V GONZALEZ','%joaqu_n%gonz_lez%','2026-06-12',30000),
  ('JOAQUIN V GONZALEZ','%joaqu_n%gonz_lez%','2026-06-17',60000),
  ('JOAQUIN V GONZALEZ','%joaqu_n%gonz_lez%','2026-06-19',41400),
  ('JOAQUIN V GONZALEZ','%joaqu_n%gonz_lez%','2026-06-26',70200),
  ('JOAQUIN V GONZALEZ','%joaqu_n%gonz_lez%','2026-07-02',49240),
  ('JOAQUIN V GONZALEZ','%joaqu_n%gonz_lez%','2026-07-11',60000),
  ('JOAQUIN V GONZALEZ','%joaqu_n%gonz_lez%','2026-07-17',60000),
  ('JOAQUIN V GONZALEZ','%joaqu_n%gonz_lez%','2026-07-24',60000),
  ('JOAQUIN V GONZALEZ','%joaqu_n%gonz_lez%','2026-07-31',60000),
  ('JOAQUIN V GONZALEZ','%joaqu_n%gonz_lez%','2026-08-07',60000),
  ('JOAQUIN V GONZALEZ','%joaqu_n%gonz_lez%','2026-08-14',60000),
  ('JOAQUIN V GONZALEZ','%joaqu_n%gonz_lez%','2026-08-21',60000),
  ('JOAQUIN V GONZALEZ','%joaqu_n%gonz_lez%','2026-08-28',60000),
  ('JOAQUIN V GONZALEZ','%joaqu_n%gonz_lez%','2026-09-04',60000),
  ('BONPLAND 800','%bonpland%800%','2026-04-10',94420),
  ('BONPLAND 800','%bonpland%800%','2026-04-15',61440),
  ('BONPLAND 800','%bonpland%800%','2026-04-22',62300),
  ('BONPLAND 800','%bonpland%800%','2026-04-29',46380),
  ('BONPLAND 800','%bonpland%800%','2026-05-06',54760),
  ('BONPLAND 800','%bonpland%800%','2026-05-13',50100),
  ('BONPLAND 800','%bonpland%800%','2026-05-20',38790),
  ('BONPLAND 800','%bonpland%800%','2026-05-27',42560),
  ('BONPLAND 800','%bonpland%800%','2026-06-10',44160),
  ('BONPLAND 800','%bonpland%800%','2026-06-17',57760),
  ('BONPLAND 800','%bonpland%800%','2026-06-24',50960),
  ('BONPLAND 800','%bonpland%800%','2026-07-02',54360),
  ('BONPLAND 800','%bonpland%800%','2026-07-08',49760),
  ('BONPLAND 800','%bonpland%800%','2026-07-22',44160)
), dom as (
  select d.clave,
         (select coalesce(u.destino,p.domicilio)
            from pedidos_distribuidora p left join clientes_unificados u on u.origen=p.domicilio
           where p.domicilio ilike d.patron
           group by coalesce(u.destino,p.domicilio)
           order by count(*) desc limit 1) as domicilio
    from (select distinct clave,patron from datos) d
)
insert into saldos_iniciales (domicilio, monto, fecha, nota)
select distinct dom.domicilio, d.monto, d.fecha::date, 'Cuaderno'
  from datos d join dom using (clave)
 where dom.domicilio is not null
   and not exists (select 1 from saldos_iniciales s
                    where coalesce((select u.destino from clientes_unificados u where u.origen=s.domicilio),s.domicilio)=dom.domicilio
                      and s.fecha::text=d.fecha and s.monto::numeric=d.monto);
