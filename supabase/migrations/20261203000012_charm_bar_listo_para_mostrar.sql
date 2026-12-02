-- Deja el Charm Bar listo para usar y para mostrar.
--
-- Hasta ahora el Charm Bar estaba escondido ("abre muy pronto"). Este script:
--   1. Agrega los 7 colores del collar: Palo rosa, Naranja, Blanco, Rosado,
--      Rojo, Vinotinto y Turquesa, cada uno con las dos formas de poner los
--      charms (fijos o removibles).
--   2. Activa el collar base y le pone una foto de ejemplo por color.
--   3. Activa 12 dijes propios de Tina (8 que ya existían y 4 nuevos) con una
--      foto de ejemplo cada uno.
--
-- Las fotos son DIBUJOS DE EJEMPLO, para que el Charm Bar no se vea vacío en la
-- presentación. Cuando tengas las fotos reales, súbelas desde el panel (Productos
-- → editar) y reemplaza estas.
--
-- ⚠ Precio y stock: el collar base vale $60.000 y cada dije $12.000 (los que ya
-- tenían precio). El stock queda en 20 por color/dije si estaba en 0. Cámbialos
-- por lo real en el panel cuando quieras.
--
-- Se puede ejecutar más de una vez sin duplicar nada.

do $$
declare
  v_stock constant integer := 20;
  v_base  bigint;
  v_cat   bigint;
  v_id    bigint;
  v_color text;
  v_modo  text;
  v_nombre text;
  v_foto  text;
  r       record;
begin
  select p.id_producto into v_base
    from public.producto p join public.categoria c using (id_categoria)
   where c.nombre = 'Charm Bar'
   order by p.id_producto limit 1;
  if v_base is null then
    raise exception 'No encuentro el collar del Charm Bar: ejecuta antes el script 10.';
  end if;

  -- 1. Los 7 colores, cada uno con las dos formas de poner los charms.
  foreach v_color in array array['Palo rosa','Naranja','Blanco','Rosado','Rojo','Vinotinto','Turquesa'] loop
    foreach v_modo in array array['Charms fijos','Charms removibles'] loop
      insert into public.variante_producto (id_producto, color, talla, stock)
      values (v_base, v_color, v_modo, v_stock)
      on conflict (id_producto, color, talla) do update
        set stock = case when public.variante_producto.stock = 0 then v_stock
                         else public.variante_producto.stock end;
    end loop;
  end loop;

  -- 2. El collar se muestra, con una foto de ejemplo por color.
  update public.producto set activo = true where id_producto = v_base;

  for r in
    select * from (values
      ('Palo rosa', 'collar-palo-rosa'), ('Naranja', 'collar-naranja'),
      ('Blanco', 'collar-blanco'), ('Rosado', 'collar-rosado'),
      ('Rojo', 'collar-rojo'), ('Vinotinto', 'collar-vinotinto'),
      ('Turquesa', 'collar-turquesa')
    ) as t(color, archivo)
  loop
    if not exists (select 1 from public.imagen_producto
                    where id_producto = v_base and color = r.color) then
      insert into public.imagen_producto (id_producto, url, ruta, orden, color)
      values (v_base, '/fotos/charm-bar/' || r.archivo || '.jpg',
              'web/fotos/charm-bar/' || r.archivo || '.jpg',
              coalesce((select max(orden) from public.imagen_producto where id_producto = v_base), 0) + 1,
              r.color);
    end if;
  end loop;

  -- 3. Los 12 dijes.
  select id_categoria into v_cat from public.categoria where nombre = 'Charms';
  for r in
    select * from (values
      ('Charm Corazón', 'dije-corazon'), ('Charm Flor', 'dije-flor'),
      ('Charm Estrella', 'dije-estrella'), ('Charm Mariposa', 'dije-mariposa'),
      ('Charm Cereza', 'dije-cereza'), ('Charm Fresa', 'dije-fresa'),
      ('Charm Hongo', 'dije-hongo'), ('Charm Letra A', 'dije-letra'),
      ('Charm Luna', 'dije-luna'), ('Charm Sol', 'dije-sol'),
      ('Charm Orquídea', 'dije-orquidea'), ('Charm Estrella de Mar', 'dije-estrellademar')
    ) as t(nombre, archivo)
  loop
    select id_producto into v_id from public.producto
     where nombre = r.nombre and id_categoria = v_cat limit 1;
    if v_id is null then
      insert into public.producto (id_categoria, nombre, descripcion, tecnica, precio, activo)
      values (v_cat, r.nombre, 'Charm hecho a mano para tu collar.', 'Hecho a mano', 12000, true)
      returning id_producto into v_id;
      insert into public.variante_producto (id_producto, color, talla, stock)
      values (v_id, 'Único', 'Única', v_stock);
    else
      update public.producto set activo = true where id_producto = v_id;
      update public.variante_producto set stock = v_stock
       where id_producto = v_id and stock = 0;
    end if;

    if not exists (select 1 from public.imagen_producto where id_producto = v_id) then
      insert into public.imagen_producto (id_producto, url, ruta, orden)
      values (v_id, '/fotos/charm-bar/' || r.archivo || '.jpg',
              'web/fotos/charm-bar/' || r.archivo || '.jpg', 1);
    end if;
  end loop;
end $$;
