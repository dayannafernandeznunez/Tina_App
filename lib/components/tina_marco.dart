import 'package:flutter/material.dart';

import '../theme/tina_tema.dart';
import 'estrella_tina.dart';

/// El sello visual de Tina: un borde con el degradado rosado → naranja
/// alrededor de una foto, una tarjeta o un bloque. El grosor ([grosor]) cambia
/// según el tamaño de la pieza (ver [TinaDegradado.bordeGrande], etc.). Lo de adentro queda
/// recortado con las esquinas redondeadas.
///
/// Con [circulo] el marco es redondo (los círculos de las categorías) y con
/// [colorBorde] el borde es de un solo color en vez del degradado (por ejemplo
/// blanco, cuando el marco va sobre una franja de color).
class TinaMarco extends StatelessWidget {
  const TinaMarco({
    super.key,
    required this.child,
    this.radio = 22,
    this.circulo = false,
    this.grosor = TinaDegradado.borde,
    this.colorBorde,
    this.relleno = TinaColores.blanco,
  });

  final Widget child;
  final double radio;
  final bool circulo;
  final double grosor;
  final Color? colorBorde;

  /// Lo que se ve detrás del contenido (en las fotos casi no se nota).
  final Color relleno;

  @override
  Widget build(BuildContext context) {
    final exterior = circulo
        ? const BoxDecoration(shape: BoxShape.circle)
        : BoxDecoration(borderRadius: BorderRadius.circular(radio));
    return DecoratedBox(
      decoration: exterior.copyWith(
        color: colorBorde,
        gradient: colorBorde == null ? TinaDegradado.diagonal : null,
      ),
      child: Padding(
        padding: EdgeInsets.all(grosor),
        child: circulo
            ? ClipOval(
                child: ColoredBox(color: relleno, child: child),
              )
            : ClipRRect(
                borderRadius: BorderRadius.circular(
                  (radio - grosor).clamp(0, double.infinity),
                ),
                child: ColoredBox(color: relleno, child: child),
              ),
      ),
    );
  }
}

/// El espacio de una foto que todavía no se ha subido: durazno y rosado muy
/// suaves con "✦ Foto pronto" (o el [texto] que se le pase).
class TinaFotoVacia extends StatelessWidget {
  const TinaFotoVacia({
    super.key,
    this.texto = 'Foto pronto',
    this.conTexto = true,
  });

  final String texto;

  /// Sin texto queda solo la estrella (para espacios muy pequeños).
  final bool conTexto;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(gradient: TinaDegradado.vacio),
      child: Center(
        child: conTexto
            ? Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 6,
                children: [
                  const EstrellaTina(tamano: 11, color: TinaColores.naranja),
                  Flexible(
                    child: Text(
                      texto,
                      textAlign: TextAlign.center,
                      style: TinaTipografia.estilo(
                        tamano: 13,
                        peso: FontWeight.w600,
                        color: TinaColores.rosa,
                      ),
                    ),
                  ),
                ],
              )
            : const EstrellaTina(tamano: 18, color: TinaColores.durazno),
      ),
    );
  }
}

/// Franja rellena con el degradado, como las líneas del dibujo de Tina.
class TinaFranja extends StatelessWidget {
  const TinaFranja({super.key, this.alto = 10});

  final double alto;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: alto,
      decoration: const BoxDecoration(gradient: TinaDegradado.horizontal),
    );
  }
}

/// Pastilla con el degradado (etiquetas como "Pocas unidades").
class TinaPastilla extends StatelessWidget {
  const TinaPastilla({super.key, required this.texto, this.oscura = false});

  final String texto;

  /// Para avisos como "Agotado", que no deben verse como una promoción.
  final bool oscura;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: oscura ? TinaColores.tinta : null,
        gradient: oscura ? null : TinaDegradado.horizontal,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        texto,
        style: TinaTipografia.estilo(
          tamano: 11,
          peso: FontWeight.w800,
          color: TinaColores.blanco,
        ),
      ),
    );
  }
}
