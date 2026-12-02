import 'package:flutter/material.dart';

import '../theme/tina_tema.dart';
import 'tina_hover.dart';
import 'tina_imagen_completa.dart';
import 'tina_marco.dart';

/// Tarjeta de un producto en las listas: la foto manda. Debajo van el nombre,
/// el precio y los puntos con los colores disponibles. Con el mouse encima se
/// ve la segunda foto, si el producto la tiene.
///
/// La foto va dentro del borde de 2 mm con el degradado de Tina; sin foto se
/// ve el espacio suave de "Foto pronto".
class TinaTarjetaProducto extends StatelessWidget {
  const TinaTarjetaProducto({
    super.key,
    required this.nombre,
    required this.precio,
    required this.categoria,
    required this.colores,
    required this.onTap,
    this.foto,
    this.fotoAlterna,
    this.agotado = false,
    this.pocasUnidades = false,
  });

  /// Dirección de la foto principal.
  final String? foto;

  /// La segunda foto, que aparece al pasar el mouse.
  final String? fotoAlterna;

  final String nombre;
  final String precio;
  final String categoria;
  final List<Color> colores;
  final bool agotado;
  final bool pocasUnidades;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final etiqueta = agotado
        ? 'Agotado'
        : pocasUnidades
        ? 'Pocas unidades'
        : null;
    return Semantics(
      button: true,
      label: 'Ver $nombre',
      excludeSemantics: true,
      onTap: onTap,
      child: TinaHover(
        builder: (context, encima) => GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            spacing: 10,
            children: [
              AspectRatio(
                aspectRatio: 0.9,
                child: TinaMarco(
                  radio: 24,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (foto != null)
                        TinaImagenCompleta(url: foto!, radio: 0)
                      else
                        const TinaFotoVacia(),
                      if (fotoAlterna != null)
                        AnimatedOpacity(
                          key: const ValueKey('foto-alterna'),
                          opacity: encima ? 1 : 0,
                          duration: const Duration(milliseconds: 220),
                          child: TinaImagenCompleta(
                            url: fotoAlterna!,
                            radio: 0,
                          ),
                        ),
                      if (agotado)
                        ColoredBox(
                          color: TinaColores.blanco.withValues(alpha: 0.35),
                        ),
                      if (etiqueta != null)
                        Positioned(
                          top: 10,
                          left: 10,
                          child: TinaPastilla(
                            key: const ValueKey('etiqueta-stock'),
                            texto: etiqueta,
                            oscura: agotado,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 4,
                  children: [
                    Text(
                      nombre,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TinaTipografia.estilo(
                        tamano: 14.5,
                        peso: FontWeight.w600,
                        altura: 1.2,
                        color: encima
                            ? TinaColores.rosaFuerte
                            : TinaColores.tinta,
                      ),
                    ),
                    Text(
                      precio,
                      style: TinaTipografia.estilo(
                        tamano: 15,
                        peso: FontWeight.w800,
                        color: TinaColores.naranja,
                      ),
                    ),
                    if (colores.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Wrap(
                          spacing: 5,
                          runSpacing: 5,
                          children: [
                            for (final color in colores)
                              Container(
                                width: 14,
                                height: 14,
                                decoration: BoxDecoration(
                                  color: color,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: TinaColores.melocoton,
                                    width: 1.5,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
