import 'package:flutter/material.dart';

import '../components/components.dart';
import '../logic/charm_bar.dart';
import '../logic/vistas.dart';
import '../models/models.dart';
import '../theme/tina_tema.dart';
import '../utils/adaptable.dart';

/// Portada de la tienda, tal como la dibujó Tina: fondo blanco y, como sello,
/// el degradado rosado → naranja en franjas y bordes.
///
/// 1. Franja con "Tan latinas, como tú, y como ellas" y fotos que se deslizan.
/// 2. Cúpula de color con "estamos listas para acompañarte" y las categorías
///    en círculos (en celular solo las tres primeras, para que quede simétrico).
/// 3. Una sección por categoría, el Charm Bar, las colecciones y el pie.
class InicioPage extends StatelessWidget {
  const InicioPage({
    super.key,
    required this.productos,
    required this.categorias,
    required this.promociones,
    required this.unidadesCarrito,
    required this.onProducto,
    required this.onCategoria,
    required this.onCarrito,
    required this.onLogo,
    required this.onNav,
    this.fotoPortada,
    this.fotoBannerCharmBar,
    this.colecciones = const [],
    this.onColeccion,
    this.enlaces = const EnlacesTienda(),
  });

  /// Las colecciones visibles (con su foto) y a dónde lleva cada una.
  final List<ItemCategoria> colecciones;
  final ValueChanged<String>? onColeccion;

  /// Foto del banner "Arma tu collar" (la sube la administradora).
  final String? fotoBannerCharmBar;

  /// El Charm Bar, las colecciones y el buscador.
  final EnlacesTienda enlaces;

  /// Foto de la portada que sube la administradora (puede no haber ninguna).
  final String? fotoPortada;

  final List<ProductoVista> productos;
  final List<String> categorias;
  final List<Promocion> promociones;
  final int unidadesCarrito;
  final ValueChanged<int> onProducto;

  /// `null` significa "Todos".
  final ValueChanged<String?> onCategoria;
  final VoidCallback onCarrito;
  final VoidCallback onLogo;
  final ValueChanged<DestinoNav> onNav;

  /// Cuántos productos se ven de cada categoría en el inicio.
  static const int porSeccion = 4;

  /// El orden en que Tina quiere ver sus categorías; las demás van después.
  static const List<String> ordenPreferido = [
    'Aretes',
    'Collares',
    'Pulseras',
    'Llaveros',
    'Charm Bar',
    'Totes',
  ];

  /// Las categorías en el orden de Tina.
  static List<String> ordenar(List<String> categorias) {
    int posicion(String c) {
      final i = ordenPreferido.indexOf(c);
      return i < 0 ? ordenPreferido.length : i;
    }

    final copia = [...categorias];
    // Orden estable: las que no están en la lista conservan su orden.
    final conIndice = [for (var i = 0; i < copia.length; i++) (copia[i], i)];
    conIndice.sort((a, b) {
      final p = posicion(a.$1).compareTo(posicion(b.$1));
      return p != 0 ? p : a.$2.compareTo(b.$2);
    });
    return [for (final c in conIndice) c.$1];
  }

  @override
  Widget build(BuildContext context) {
    final ordenadas = ordenar(categorias);
    final items = [
      for (final c in ordenadas)
        ItemCategoria(
          nombre: c,
          foto: productos
              .where((p) => p.categoria == c && p.fotos.isNotEmpty)
              .map((p) => p.fotos.first)
              .firstOrNull,
        ),
    ];
    // El collar base del Charm Bar no se vende suelto: tiene su propio armador.
    final secciones = [
      for (final c in ordenadas)
        if (c != CharmBar.categoriaBase)
          (c, productos.where((p) => p.categoria == c && p.producto.activo)),
    ].where((s) => s.$2.isNotEmpty).toList();

    // Las fotos de la franja: la portada (si hay) y una por producto. El collar
    // base y los dijes del Charm Bar no van aquí: se eligen en su armador.
    final fotosFranja = <_FotoFranja>[
      if (fotoPortada != null) _FotoFranja(url: fotoPortada!),
      for (final p in productos)
        if (p.producto.activo &&
            p.fotos.isNotEmpty &&
            p.categoria != CharmBar.categoriaBase &&
            p.categoria != CharmBar.categoriaCharms)
          _FotoFranja(
            url: p.fotos.first,
            deProducto: true,
            etiqueta: p.categoria,
            onTap: () => onProducto(p.producto.idProducto),
          ),
    ];

    final ancho = MediaQuery.sizeOf(context).width;

    return TinaScaffold(
      activo: DestinoNav.inicio,
      conPromo: true,
      enlaces: enlaces,
      unidadesCarrito: unidadesCarrito,
      onNav: onNav,
      onCarrito: onCarrito,
      onLogo: onLogo,
      cuerpo: ListView(
        padding: const EdgeInsets.only(bottom: 28),
        children: [
          // La franja de color y las esquinas de la cúpula son un solo bloque:
          // no hay nada blanco entre las dos.
          _FranjaPortada(fotos: fotosFranja),
          // Sube un píxel sobre la franja para que no asome una línea entre las dos.
          Transform.translate(
            offset: const Offset(0, -1),
            child: _Cupula(
              categorias: items,
              onCategoria: onCategoria,
              // En celular solo caben tres círculos de forma simétrica.
              maximo: ancho < 600 ? 3 : null,
            ),
          ),
          for (final s in secciones) ...[
            const SizedBox(height: 40),
            TinaCentrado(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TinaTituloSeccion(
                    titulo: s.$1,
                    onVerTodo: () => onCategoria(s.$1),
                    claveVerTodo: ValueKey('ver-mas-${s.$1}'),
                  ),
                  const SizedBox(height: 16),
                  TinaGrillaProductos(
                    productos: s.$2.take(porSeccion).toList(),
                    onProducto: onProducto,
                  ),
                ],
              ),
            ),
          ],
          if (enlaces.onCharmBar != null) ...[
            const SizedBox(height: 48),
            TinaCentrado(
              child: _BannerCharmBar(
                foto: fotoBannerCharmBar,
                onTap: enlaces.onCharmBar!,
              ),
            ),
          ],
          if (colecciones.isNotEmpty && onColeccion != null) ...[
            const SizedBox(height: 48),
            TinaCentrado(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TinaTituloSeccion(
                    titulo: 'Colecciones',
                    subtitulo: 'Piezas que van juntas',
                    key: const ValueKey('titulo-colecciones'),
                    onVerTodo: enlaces.onColecciones,
                  ),
                  const SizedBox(height: 16),
                  TinaMosaicoCategorias(
                    key: const ValueKey('mosaico-colecciones'),
                    categorias: colecciones,
                    onTap: onColeccion!,
                  ),
                ],
              ),
            ),
          ],
          if (promociones.any((p) => p.activa)) ...[
            const SizedBox(height: 48),
            TinaCentrado(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const TinaTituloSeccion(titulo: 'Beneficios Tina'),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 12,
                    runSpacing: 10,
                    children: [
                      for (final promo in promociones.where((p) => p.activa))
                        TinaEtiquetaDescuento(
                          texto: promo.nombre,
                          tono: promo.tipo == 'primera_compra'
                              ? TonoEtiqueta.fuerte
                              : TonoEtiqueta.suave,
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 48),
          const TinaCentrado(child: TinaGarantias()),
          const SizedBox(height: 40),
          TinaCentrado(
            child: TinaPiePagina(
              categorias: ordenadas,
              onCategoria: onCategoria,
              onLogo: onLogo,
              enlaces: enlaces,
            ),
          ),
        ],
      ),
    );
  }
}

/// Una foto de la franja de la portada.
class _FotoFranja {
  const _FotoFranja({
    required this.url,
    this.etiqueta,
    this.onTap,
    this.deProducto = false,
  });

  final String url;

  /// Las fotos de productos se ven completas; la portada llena su marco.
  final bool deProducto;
  final String? etiqueta;
  final VoidCallback? onTap;
}

/// La franja de la portada entre dos líneas de color: el lema a la izquierda
/// (arriba en celular) y las fotos en fila, que se deslizan de lado. La última
/// queda cortada a propósito para que se note que hay más.
class _FranjaPortada extends StatelessWidget {
  const _FranjaPortada({required this.fotos});

  final List<_FotoFranja> fotos;

  /// Mientras haya pocas fotos, se completan con espacios de "Foto".
  static const int minimo = 4;

  @override
  Widget build(BuildContext context) {
    final grande = esEscritorio(context);
    final lema = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Tan latinas',
          style: TinaTipografia.estilo(
            tamano: grande ? 62 : 44,
            peso: FontWeight.w800,
            color: TinaColores.blanco,
            espaciado: grande ? -1.6 : -1.1,
            altura: 0.98,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'como tú, y como ellas',
          style: TinaTipografia.serif(
            tamano: grande ? 46 : 32,
            color: const Color(0xFFFFF4EA),
            altura: 1,
          ),
        ),
      ],
    );

    // Toda la franja va rellena con el degradado: el lema y las fotos encima.
    return Container(
      key: const ValueKey('franja-portada'),
      decoration: const BoxDecoration(gradient: TinaDegradado.horizontal),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: grande ? 44 : 34),
        child: LayoutBuilder(
          builder: (context, restricciones) {
            final margen = grande ? 24.0 : 20.0;
            if (grande) {
              return Row(
                children: [
                  SizedBox(width: margen),
                  SizedBox(width: 340, child: lema),
                  const SizedBox(width: 28),
                  Expanded(child: _Carrusel(fotos: fotos, anchoFoto: 210)),
                ],
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: margen),
                  child: lema,
                ),
                const SizedBox(height: 18),
                _Carrusel(
                  fotos: fotos,
                  anchoFoto: restricciones.maxWidth * 0.62,
                  margenInicial: margen,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Carrusel extends StatelessWidget {
  const _Carrusel({
    required this.fotos,
    required this.anchoFoto,
    this.margenInicial = 0,
  });

  final List<_FotoFranja> fotos;
  final double anchoFoto;
  final double margenInicial;

  @override
  Widget build(BuildContext context) {
    final alto = anchoFoto * 1.25;
    final vacios = (_FranjaPortada.minimo - fotos.length).clamp(0, 99);
    return SizedBox(
      height: alto,
      child: ListView(
        key: const ValueKey('franja-fotos'),
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.only(left: margenInicial, right: 20),
        children: [
          for (final f in fotos) _ItemFranja(foto: f, ancho: anchoFoto),
          for (var i = 0; i < vacios; i++)
            _ItemFranja(foto: null, ancho: anchoFoto),
        ],
      ),
    );
  }
}

class _ItemFranja extends StatelessWidget {
  const _ItemFranja({required this.foto, required this.ancho});

  final _FotoFranja? foto;
  final double ancho;

  @override
  Widget build(BuildContext context) {
    final f = foto;
    final marco = TinaMarco(
      radio: 26,
      grosor: TinaDegradado.bordeGrande,
      colorBorde: TinaColores.blanco,
      child: f == null
          ? const TinaFotoVacia(texto: 'Foto')
          : Stack(
              fit: StackFit.expand,
              children: [
                if (f.deProducto)
                  TinaImagenCompleta(url: f.url, radio: 0)
                else
                  TinaImagenRed(url: f.url, radio: 0),
                if (f.etiqueta != null)
                  Positioned(
                    left: 10,
                    bottom: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: TinaColores.blanco,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        f.etiqueta!,
                        style: TinaTipografia.estilo(
                          tamano: 12,
                          peso: FontWeight.w800,
                          color: TinaColores.rosaFuerte,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
    );
    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: SizedBox(
        width: ancho,
        child: f?.onTap == null
            ? marco
            : MouseRegion(
                cursor: SystemMouseCursors.click,
                child: GestureDetector(onTap: f!.onTap, child: marco),
              ),
      ),
    );
  }
}

/// La cúpula invertida: el bloque lleva el degradado y, adentro, una cúpula
/// blanca con "estamos listas para acompañarte" y las categorías en círculos
/// con el borde de Tina. El color se ve solo en las esquinas de afuera.
class _Cupula extends StatelessWidget {
  const _Cupula({
    required this.categorias,
    required this.onCategoria,
    this.maximo,
  });

  final List<ItemCategoria> categorias;
  final ValueChanged<String?> onCategoria;
  final int? maximo;

  @override
  Widget build(BuildContext context) {
    final grande = esEscritorio(context);
    return LayoutBuilder(
      builder: (context, restricciones) {
        final ancho = restricciones.maxWidth;
        return Container(
          key: const ValueKey('cupula-categorias'),
          width: double.infinity,
          decoration: const BoxDecoration(gradient: TinaDegradado.horizontal),
          // El degradado asoma en las esquinas de arriba y en una banda al pie.
          padding: EdgeInsets.only(bottom: grande ? 36 : 26),
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(
              16,
              grande ? 140 : 110,
              16,
              grande ? 44 : 30,
            ),
            decoration: BoxDecoration(
              color: TinaColores.crema,
              borderRadius: BorderRadius.vertical(
                // Cuanto más alto el radio, más ancho el arco de color.
                top: Radius.elliptical(ancho / 2, grande ? 260 : 140),
              ),
            ),
            child: Column(
              children: [
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: 'estamos ',
                        style: TinaTipografia.estilo(
                          tamano: grande ? 34 : 26,
                          peso: FontWeight.w800,
                          color: TinaColores.naranja,
                          espaciado: -0.6,
                        ),
                      ),
                      TextSpan(
                        text: 'listas para acompañarte',
                        style: TinaTipografia.serif(
                          tamano: grande ? 34 : 26,
                          color: TinaColores.rosa,
                        ),
                      ),
                    ],
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: grande ? 22 : 18),
                Center(
                  child: TinaCirculosCategorias(
                    categorias: categorias,
                    onTap: onCategoria,
                    mostrarTodos: false,
                    maximo: maximo,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// El banner "Arma tu propio collar": blanco con el borde de Tina, el texto a
/// un lado y la foto del Charm Bar al otro (o su espacio, mientras no la haya).
class _BannerCharmBar extends StatelessWidget {
  const _BannerCharmBar({required this.onTap, this.foto});

  final String? foto;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final grande = esEscritorio(context);
    final texto = Padding(
      padding: EdgeInsets.all(grande ? 40 : 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'CHARM BAR',
            style: TinaTipografia.estilo(
              tamano: 12,
              peso: FontWeight.w800,
              color: TinaColores.rosaFuerte,
              espaciado: 1.8,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Arma tu',
            style: TinaTipografia.estilo(
              tamano: grande ? 54 : 38,
              peso: FontWeight.w800,
              color: TinaColores.naranja,
              espaciado: -1.2,
              altura: 0.98,
            ),
          ),
          Text(
            'propio collar',
            style: TinaTipografia.serif(
              tamano: grande ? 50 : 36,
              color: TinaColores.rosa,
              altura: 1,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Elige el color de la cadena, cómo quieres los charms y los que '
            'cuentan tu historia.',
            style: TinaTipografia.estilo(
              tamano: 15,
              color: TinaColores.marron,
              altura: 1.4,
            ),
          ),
          const SizedBox(height: 18),
          Semantics(
            button: true,
            label: 'Empezar a armar',
            excludeSemantics: true,
            onTap: onTap,
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                key: const ValueKey('banner-charm-bar'),
                onTap: onTap,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 13,
                  ),
                  decoration: BoxDecoration(
                    gradient: TinaDegradado.horizontal,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    'Empezar a armar →',
                    style: TinaTipografia.estilo(
                      tamano: 15,
                      peso: FontWeight.w800,
                      color: TinaColores.blanco,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
    // Va dentro del marco del banner: sin borde propio, para no apilar dos.
    final imagen = ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: foto == null
          ? const TinaFotoVacia(texto: 'Foto del Charm Bar')
          : TinaImagenRed(url: foto!, radio: 0),
    );
    return TinaMarco(
      radio: 32,
      child: grande
          ? IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: texto),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 300),
                        child: imagen,
                      ),
                    ),
                  ),
                ],
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                texto,
                Padding(
                  padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
                  child: SizedBox(height: 220, child: imagen),
                ),
              ],
            ),
    );
  }
}
