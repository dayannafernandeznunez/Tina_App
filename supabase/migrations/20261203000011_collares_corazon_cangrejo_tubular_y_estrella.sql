-- Cuatro collares nuevos, cada uno UNO solo con sus colores y fotos.
--
--   Collar Corazón de Mostacilla  $30.000   Rojo, Rosado, Negro
--   Collar Cangrejo de Mostacilla $30.000   Rojo
--   Collar Tubular de Mostacilla  $30.000   Multicolor, Rosado
--   Collar Estrella de Mar        $30.000   Azul, Naranja, Turquesa
--
-- Las fotos están en la carpeta web/fotos/ de la tienda (se publican con ella),
-- por eso su dirección empieza por /fotos/. Las que no tienen color son
-- "generales": se ven con todos los colores (la foto del corazón y la de las
-- estrellas muestran los tres colores juntos).
--
-- ⚠ PRECIO Y STOCK: el precio está en 30.000 (como los demás collares) y el
-- stock en v_stock, que es cuántas piezas hay de CADA color. Pongo 3 para
-- empezar; cámbialos por lo real ANTES de ejecutar el script, o corrígelos
-- después en el panel (Productos → editar).
--
-- Se puede ejecutar más de una vez: si el producto ya existe, no lo repite.

do $$
declare
  v_stock constant integer := 3;
  v_base  constant text    := '/fotos/';
  v_ruta  constant text    := 'web/fotos/';
  v_cat   bigint;
  v_id    bigint;
begin
  select id_categoria into v_cat from public.categoria where nombre = 'Collares';

  -- ---------------------------------------------- Collar Corazón de Mostacilla --
  if not exists (select 1 from public.producto where nombre = 'Collar Corazón de Mostacilla') then
    insert into public.producto (id_categoria, nombre, descripcion, tecnica, precio, activo)
    values (v_cat, 'Collar Corazón de Mostacilla',
            'Collar de cuentas blancas y negras con un corazón tejido a mano. Elige el color de tu corazón.',
            'Mostacilla tejida a mano', 30000, true)
    returning id_producto into v_id;

    insert into public.variante_producto (id_producto, color, talla, stock) values
      (v_id, 'Rojo',   'Única', v_stock),
      (v_id, 'Rosado', 'Única', v_stock),
      (v_id, 'Negro',  'Única', v_stock);

    insert into public.imagen_producto (id_producto, url, ruta, orden, color) values
      (v_id, v_base || 'collar-corazon-grupo.jpg',  v_ruta || 'collar-corazon-grupo.jpg',  1, null),
      (v_id, v_base || 'collar-corazon-rosado.jpg', v_ruta || 'collar-corazon-rosado.jpg', 2, 'Rosado');
  end if;

  -- --------------------------------------------- Collar Cangrejo de Mostacilla --
  if not exists (select 1 from public.producto where nombre = 'Collar Cangrejo de Mostacilla') then
    insert into public.producto (id_categoria, nombre, descripcion, tecnica, precio, activo)
    values (v_cat, 'Collar Cangrejo de Mostacilla',
            'Collar de cuentas blancas y negras con un cangrejo rojo tejido a mano.',
            'Mostacilla tejida a mano', 30000, true)
    returning id_producto into v_id;

    insert into public.variante_producto (id_producto, color, talla, stock) values
      (v_id, 'Rojo', 'Única', v_stock);

    insert into public.imagen_producto (id_producto, url, ruta, orden, color) values
      (v_id, v_base || 'collar-cangrejo-1.jpg', v_ruta || 'collar-cangrejo-1.jpg', 1, 'Rojo'),
      (v_id, v_base || 'collar-cangrejo-2.jpg', v_ruta || 'collar-cangrejo-2.jpg', 2, 'Rojo');
  end if;

  -- ---------------------------------------------- Collar Tubular de Mostacilla --
  if not exists (select 1 from public.producto where nombre = 'Collar Tubular de Mostacilla') then
    insert into public.producto (id_categoria, nombre, descripcion, tecnica, precio, activo)
    values (v_cat, 'Collar Tubular de Mostacilla',
            'Collar tejido en forma de tubo con cuentas de colores, cierre dorado y cadena para ajustarlo a tu cuello.',
            'Mostacilla tejida a mano', 30000, true)
    returning id_producto into v_id;

    insert into public.variante_producto (id_producto, color, talla, stock) values
      (v_id, 'Multicolor', 'Única', v_stock),
      (v_id, 'Rosado',     'Única', v_stock);

    insert into public.imagen_producto (id_producto, url, ruta, orden, color) values
      (v_id, v_base || 'collar-tubular-multicolor.jpg', v_ruta || 'collar-tubular-multicolor.jpg', 1, 'Multicolor'),
      (v_id, v_base || 'collar-tubular-rosado.jpg',     v_ruta || 'collar-tubular-rosado.jpg',     2, 'Rosado');
  end if;

  -- ----------------------------------------------------- Collar Estrella de Mar --
  if not exists (select 1 from public.producto where nombre = 'Collar Estrella de Mar') then
    insert into public.producto (id_categoria, nombre, descripcion, tecnica, precio, activo)
    values (v_cat, 'Collar Estrella de Mar',
            'Collar de cuentas blancas y negras con una estrella de mar tejida a mano. Elige el color de tu estrella.',
            'Mostacilla tejida a mano', 30000, true)
    returning id_producto into v_id;

    insert into public.variante_producto (id_producto, color, talla, stock) values
      (v_id, 'Azul',      'Única', v_stock),
      (v_id, 'Naranja',   'Única', v_stock),
      (v_id, 'Turquesa',  'Única', v_stock);

    insert into public.imagen_producto (id_producto, url, ruta, orden, color) values
      (v_id, v_base || 'collar-estrellas-1.jpg', v_ruta || 'collar-estrellas-1.jpg', 1, null),
      (v_id, v_base || 'collar-estrellas-2.jpg', v_ruta || 'collar-estrellas-2.jpg', 2, null);
  end if;
end $$;
