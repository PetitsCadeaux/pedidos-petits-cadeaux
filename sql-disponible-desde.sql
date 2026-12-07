-- "Disponible desde": el producto se ve ya en la tienda y en la lista de comercios,
-- con la leyenda "Disponible a partir del DD/MM", y los pedidos que lo incluyen se
-- entregan desde esa fecha. Correr UNA vez en Supabase > SQL Editor.
alter table productos_catalogo add column if not exists disponible_desde date;
