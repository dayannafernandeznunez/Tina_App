-- Tres productos nuevos con sus colores y fotos, y la foto de la portada.
--
--   Collar Corazones          $30.000   Blanco, Rojo
--   Aretes Orquídea           $25.000   Blanco, Fucsia, Lila
--   Collar Flor de Mostacilla $30.000   Rojo, Dorado, Vinotinto, Negro
--
-- Cada producto es UNO solo con varios colores (cada color es una variante con
-- sus fotos), no un producto por color.
--
-- Las fotos están en la carpeta web/fotos/ de la tienda (se publican con ella),
-- por eso su dirección empieza por /fotos/. Más adelante puedes cambiarlas desde
-- el panel, en Productos → Fotos.
--
-- ⚠ STOCK: abajo, en v_stock, está cuántas piezas hay de CADA color. Pongo 3
-- para empezar; cámbialo por lo que de verdad tengas ANTES de ejecutar el
-- script, o corrígelo después en el panel (Productos → editar → stock).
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
  -- ------------------------------------------------------ Collar Corazones --
  if not exists (select 1 from public.producto where nombre = 'Collar Corazones') then
    select id_categoria into v_cat from public.categoria where nombre = 'Collares';
    insert into public.producto (id_categoria, nombre, descripcion, tecnica, precio, activo)
    values (v_cat, 'Collar Corazones',
            'Collar de cristales con corazones brillantes y detalles dorados, con cierre dorado. Hecho a mano.',
            'Cristales y corazones ensartados a mano', 30000, true)
    returning id_producto into v_id;

    insert into public.variante_producto (id_producto, color, talla, stock) values
      (v_id, 'Blanco', 'Única', v_stock),
      (v_id, 'Rojo',   'Única', v_stock);

    insert into public.imagen_producto (id_producto, url, ruta, orden, color) values
      (v_id, v_base || 'collar-corazones-blanco-1.jpg', v_ruta || 'collar-corazones-blanco-1.jpg', 1, 'Blanco'),
      (v_id, v_base || 'collar-corazones-blanco-2.jpg', v_ruta || 'collar-corazones-blanco-2.jpg', 2, 'Blanco'),
      (v_id, v_base || 'collar-corazones-blanco-3.jpg', v_ruta || 'collar-corazones-blanco-3.jpg', 3, 'Blanco'),
      (v_id, v_base || 'collar-corazones-rojo-1.jpg',   v_ruta || 'collar-corazones-rojo-1.jpg',   4, 'Rojo'),
      (v_id, v_base || 'collar-corazones-rojo-2.jpg',   v_ruta || 'collar-corazones-rojo-2.jpg',   5, 'Rojo'),
      (v_id, v_base || 'collar-corazones-rojo-3.jpg',   v_ruta || 'collar-corazones-rojo-3.jpg',   6, 'Rojo');
  end if;

  -- --------------------------------------------------------- Aretes Orquídea --
  if not exists (select 1 from public.producto where nombre = 'Aretes Orquídea') then
    select id_categoria into v_cat from public.categoria where nombre = 'Aretes';
    insert into public.producto (id_categoria, nombre, descripcion, tecnica, precio, activo)
    values (v_cat, 'Aretes Orquídea',
            'Aretes con forma de orquídea, pintados a mano. Livianos y con mucho detalle.',
            'Porcelanicrón moldeado a mano', 25000, true)
    returning id_producto into v_id;

    insert into public.variante_producto (id_producto, color, talla, stock) values
      (v_id, 'Blanco', 'Única', v_stock),
      (v_id, 'Fucsia', 'Única', v_stock),
      (v_id, 'Lila',   'Única', v_stock);

    insert into public.imagen_producto (id_producto, url, ruta, orden, color) values
      (v_id, v_base || 'aretes-orquidea-blanco.jpg', v_ruta || 'aretes-orquidea-blanco.jpg', 1, 'Blanco'),
      (v_id, v_base || 'aretes-orquidea-fucsia.jpg', v_ruta || 'aretes-orquidea-fucsia.jpg', 2, 'Fucsia'),
      (v_id, v_base || 'aretes-orquidea-lila.jpg',   v_ruta || 'aretes-orquidea-lila.jpg',   3, 'Lila');
  end if;

  -- ------------------------------------------------ Collar Flor de Mostacilla --
  if not exists (select 1 from public.producto where nombre = 'Collar Flor de Mostacilla') then
    select id_categoria into v_cat from public.categoria where nombre = 'Collares';
    insert into public.producto (id_categoria, nombre, descripcion, tecnica, precio, activo)
    values (v_cat, 'Collar Flor de Mostacilla',
            'Collar largo de mostacilla con una flor tejida. Se amarra al cuello como más te guste.',
            'Mostacilla tejida a mano', 30000, true)
    returning id_producto into v_id;

    insert into public.variante_producto (id_producto, color, talla, stock) values
      (v_id, 'Rojo',      'Única', v_stock),
      (v_id, 'Dorado',    'Única', v_stock),
      (v_id, 'Vinotinto', 'Única', v_stock),
      (v_id, 'Negro',     'Única', v_stock);

    insert into public.imagen_producto (id_producto, url, ruta, orden, color) values
      (v_id, v_base || 'collar-flor-rojo.jpg',      v_ruta || 'collar-flor-rojo.jpg',      1, 'Rojo'),
      (v_id, v_base || 'collar-flor-dorado.jpg',    v_ruta || 'collar-flor-dorado.jpg',    2, 'Dorado'),
      (v_id, v_base || 'collar-flor-vinotinto.jpg', v_ruta || 'collar-flor-vinotinto.jpg', 3, 'Vinotinto'),
      (v_id, v_base || 'collar-flor-negro.jpg',     v_ruta || 'collar-flor-negro.jpg',     4, 'Negro');
  end if;
end $$;

-- La foto de la modelo, como foto grande de la portada del inicio.
update public.ajuste_sitio
   set url = '/fotos/banner-modelo.jpg',
       ruta = 'web/fotos/banner-modelo.jpg',
       actualizado = now()
 where clave = 'portada_inicio';
