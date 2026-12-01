import 'package:flutter/material.dart';

import '../utils/adaptable.dart';
import '../theme/tina_tema.dart';

/// Banda de título rellena con el degradado rosado → naranja de Tina. Los
/// textos que lleve dentro deben ser blancos.
class TinaEncabezadoMarca extends StatelessWidget {
  const TinaEncabezadoMarca({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final grande = esEscritorio(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: TinaDegradado.horizontal,
        borderRadius: BorderRadius.circular(grande ? 36 : 28),
      ),
      child: Padding(
        padding: grande
            ? const EdgeInsets.fromLTRB(40, 36, 40, 36)
            : const EdgeInsets.fromLTRB(24, 28, 24, 28),
        child: SizedBox(width: double.infinity, child: child),
      ),
    );
  }
}
