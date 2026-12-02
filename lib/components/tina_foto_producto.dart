import 'package:flutter/material.dart';

import '../theme/tina_tema.dart';
import 'tina_hover.dart';
import 'estrella_tina.dart';
import 'tina_imagen_completa.dart';
import 'tina_marco.dart';

/// Galería de fotos de un producto con flechas y puntos, dentro del borde de
/// Tina. Sin fotos se ve el espacio suave de "Foto pronto".
class TinaFotoProducto extends StatelessWidget {
  const TinaFotoProducto({
    super.key,
    required this.total,
    required this.actual,
    required this.onCambiar,
    this.fotos = const [],
  });

  /// Direcciones de las fotos reales. Si está vacía se ve "Foto pronto".
  final List<String> fotos;

  final int total;
  final int actual;
  final ValueChanged<int> onCambiar;

  /// Proporción del marco (ancho / alto): la misma de las fotos de los productos
  /// (900 × 1000), para que se vean completas, sin cortarles arriba ni abajo.
  static const double formatoFoto = 0.9;

  void _mover(int paso) => onCambiar((actual + paso + total) % total);

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 12,
      children: [
        AspectRatio(
          aspectRatio: formatoFoto,
          child: TinaMarco(
            radio: 30,
            grosor: TinaDegradado.bordeGrande,
            child: Stack(
              children: [
                if (fotos.isNotEmpty)
                  Positioned.fill(
                    child: TinaImagenCompleta(
                      key: ValueKey('foto-$actual'),
                      url: fotos[actual % fotos.length],
                      radio: 0,
                    ),
                  )
                else
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: const BoxDecoration(
                        gradient: TinaDegradado.vacio,
                      ),
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          spacing: 8,
                          children: [
                            const EstrellaTina(
                              tamano: 30,
                              color: TinaColores.naranja,
                            ),
                            Text(
                              'Foto ${actual + 1} de $total',
                              style: TinaTipografia.serif(
                                tamano: 22,
                                color: TinaColores.rosa,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                if (total > 1) ...[
                  Positioned(
                    left: 12,
                    top: 0,
                    bottom: 0,
                    child: Center(
                      child: _Flecha(
                        llave: const ValueKey('foto-anterior'),
                        etiqueta: 'Foto anterior',
                        icono: Icons.chevron_left_rounded,
                        onTap: () => _mover(-1),
                      ),
                    ),
                  ),
                  Positioned(
                    right: 12,
                    top: 0,
                    bottom: 0,
                    child: Center(
                      child: _Flecha(
                        llave: const ValueKey('foto-siguiente'),
                        etiqueta: 'Foto siguiente',
                        icono: Icons.chevron_right_rounded,
                        onTap: () => _mover(1),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 6,
          children: [
            for (var i = 0; i < total; i++)
              TinaHover(
                builder: (context, encima) => TinaGiro(
                  encima: encima,
                  escala: 1.1,
                  vueltas: 0,
                  child: GestureDetector(
                    key: ValueKey('foto-punto-$i'),
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onCambiar(i),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        width: i == actual ? 26 : 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: i == actual
                              ? TinaColores.naranja
                              : TinaColores.dorado,
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _Flecha extends StatelessWidget {
  const _Flecha({
    required this.llave,
    required this.etiqueta,
    required this.icono,
    required this.onTap,
  });

  final Key llave;
  final String etiqueta;
  final IconData icono;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: etiqueta,
      excludeSemantics: true,
      onTap: onTap,
      child: TinaHover(
        builder: (context, encima) => TinaGiro(
          encima: encima,
          escala: 1.1,
          vueltas: 0,
          child: GestureDetector(
            key: llave,
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: Container(
              width: 40,
              height: 40,
              decoration: const BoxDecoration(
                color: TinaColores.blanco,
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: Color(0x22000000), blurRadius: 8)],
              ),
              child: Icon(icono, size: 24, color: TinaColores.tinta),
            ),
          ),
        ),
      ),
    );
  }
}
