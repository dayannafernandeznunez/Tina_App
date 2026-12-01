import 'package:flutter/material.dart';

import '../theme/tina_tema.dart';

/// Título de una sección en naranja (como "Aretes" en el dibujo de Tina), un
/// subtítulo en cursiva rosada (opcional) y, a la derecha, "Ver todo →".
class TinaTituloSeccion extends StatelessWidget {
  const TinaTituloSeccion({
    super.key,
    required this.titulo,
    this.subtitulo,
    this.onVerTodo,
    this.claveVerTodo,
  });

  final String titulo;
  final String? subtitulo;

  /// Si se pasa, aparece "Ver todo →" a la derecha del título.
  final VoidCallback? onVerTodo;
  final Key? claveVerTodo;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          spacing: 16,
          children: [
            Expanded(
              child: Text(
                titulo,
                style: TinaTipografia.estilo(
                  tamano: 28,
                  peso: FontWeight.w800,
                  color: TinaColores.naranja,
                  espaciado: -0.6,
                  altura: 1.05,
                ),
              ),
            ),
            if (onVerTodo != null)
              Semantics(
                button: true,
                label: 'Ver todo ',
                excludeSemantics: true,
                onTap: onVerTodo,
                child: MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: GestureDetector(
                    key: claveVerTodo,
                    behavior: HitTestBehavior.opaque,
                    onTap: onVerTodo,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(
                        'Ver todo →',
                        style: TinaTipografia.estilo(
                          tamano: 14,
                          peso: FontWeight.w700,
                          color: TinaColores.rosaFuerte,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
        if (subtitulo != null && subtitulo!.isNotEmpty)
          Text(
            subtitulo!,
            style: TinaTipografia.serif(tamano: 18, color: TinaColores.rosa),
          ),
      ],
    );
  }
}
