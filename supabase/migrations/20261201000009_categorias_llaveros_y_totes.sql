-- Dos categorías nuevas de la portada: Llaveros y Totes.
--
-- Salen en el dibujo de la tienda (los círculos de "estamos listas para
-- acompañarte"), pero no existían como categorías. Se crean vacías: la tienda
-- no muestra una categoría hasta que tenga al menos un producto visible, así
-- que no se ve nada a medias. Para estrenarlas, en el panel, en **Productos**,
-- crea un producto nuevo y elige la categoría "Llaveros" o "Totes".
--
-- Se puede ejecutar más de una vez sin duplicar nada.

insert into public.categoria (nombre, descripcion)
select 'Llaveros', 'Llaveros hechos a mano.'
where not exists (select 1 from public.categoria where nombre = 'Llaveros');

insert into public.categoria (nombre, descripcion)
select 'Totes', 'Totes hechos a mano.'
where not exists (select 1 from public.categoria where nombre = 'Totes');
