import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tina_app/components/tina_imagen_completa.dart';

/// Una foto de prueba: fondo beige liso y un rectángulo rojo (el "producto").
AnalisisFoto? _foto(int ancho, int alto, Rect producto) {
  final rgba = Uint8List(ancho * alto * 4);
  for (var y = 0; y < alto; y++) {
    for (var x = 0; x < ancho; x++) {
      final i = (y * ancho + x) * 4;
      final dentro =
          x >= producto.left &&
          x < producto.right &&
          y >= producto.top &&
          y < producto.bottom;
      rgba[i] = dentro ? 200 : 230;
      rgba[i + 1] = dentro ? 30 : 223;
      rgba[i + 2] = dentro ? 50 : 207;
      rgba[i + 3] = 255;
    }
  }
  return AnalisisFoto.desdePixeles(rgba, ancho, alto);
}

void main() {
  group('AnalisisFoto', () {
    test('encuentra dónde está el producto', () {
      final foto = _foto(100, 180, const Rect.fromLTRB(20, 60, 80, 120))!;

      expect(foto.aspecto, closeTo(100 / 180, 0.001));
      expect(foto.objeto.left, closeTo(0.20, 0.03));
      expect(foto.objeto.right, closeTo(0.80, 0.03));
      expect(foto.objeto.top, closeTo(60 / 180, 0.03));
      expect(foto.objeto.bottom, closeTo(120 / 180, 0.03));
    });

    test('toma el color del fondo de las orillas', () {
      final foto = _foto(100, 180, const Rect.fromLTRB(20, 60, 80, 120))!;

      for (final c in [foto.colorInicio, foto.colorMedio, foto.colorFin]) {
        expect((c.r * 255).round(), closeTo(230, 3));
        expect((c.g * 255).round(), closeTo(223, 3));
        expect((c.b * 255).round(), closeTo(207, 3));
      }
      expect(foto.fondoVertical, isTrue, reason: 'la foto es angosta');
    });

    test('una foto de estudio tiene el fondo liso', () {
      final foto = _foto(100, 180, const Rect.fromLTRB(20, 60, 80, 120))!;

      expect(foto.fondoLiso, isTrue);
    });

    test('una foto de ambiente (orilla de varios colores) no es lisa', () {
      const ancho = 100, alto = 180;
      final rgba = Uint8List(ancho * alto * 4);
      for (var y = 0; y < alto; y++) {
        for (var x = 0; x < ancho; x++) {
          final i = (y * ancho + x) * 4;
          // Franjas de colores muy distintos, como una persona con ropa y pared.
          final franja = (x ~/ 10) % 2 == 0;
          rgba[i] = franja ? 240 : 40;
          rgba[i + 1] = franja ? 200 : 90;
          rgba[i + 2] = franja ? 190 : 160;
          rgba[i + 3] = 255;
        }
      }

      final foto = AnalisisFoto.desdePixeles(rgba, ancho, alto)!;

      expect(foto.fondoLiso, isFalse);
    });

    test('una foto sin nada que se distinga cuenta como entera', () {
      final foto = _foto(100, 100, Rect.zero)!;

      expect(foto.objeto, const Rect.fromLTRB(0, 0, 1, 1));
    });

    test('una foto demasiado chica no se analiza', () {
      expect(AnalisisFoto.desdePixeles(Uint8List(16), 2, 2), isNull);
    });
  });

  group('Cómo se acomoda la foto', () {
    ModoFoto modo(double aspectoFoto, Rect objeto, {double caja = 0.9}) =>
        TinaImagenCompleta.modoPara(
          foto: AnalisisFoto(
            aspecto: aspectoFoto,
            objeto: objeto,
            colorInicio: Colors.white,
            colorMedio: Colors.white,
            colorFin: Colors.white,
            fondoVertical: aspectoFoto < 1,
          ),
          aspectoCaja: caja,
        );

    test('una foto con la forma del marco lo llena', () {
      expect(
        modo(0.9, const Rect.fromLTRB(0, 0, 1, 1)),
        ModoFoto.llenar,
        reason: 'no hay nada que cortar',
      );
    });

    test('una foto alta con el producto en el centro se recorta', () {
      // Como las fotos de las orquídeas: 768 × 1376, producto en el medio.
      expect(
        modo(0.558, const Rect.fromLTRB(0.05, 0.39, 0.95, 0.61)),
        ModoFoto.llenar,
      );
    });

    test('si el marco le cortaría un pedazo al producto, se ve entera', () {
      // Como el mostacillero: el producto casi llena la foto alta.
      expect(
        modo(0.558, const Rect.fromLTRB(0.07, 0.2057, 0.93, 0.80)),
        ModoFoto.entera,
      );
      expect(
        modo(0.558, const Rect.fromLTRB(0.05, 0.05, 0.95, 0.95)),
        ModoFoto.entera,
      );
    });

    test('una foto ancha con el producto a lo ancho se ve entera', () {
      expect(modo(1.78, const Rect.fromLTRB(0, 0.1, 1, 0.9)), ModoFoto.entera);
    });

    test('una foto de ambiente siempre llena el marco', () {
      final foto = AnalisisFoto(
        aspecto: 1.83,
        objeto: const Rect.fromLTRB(0, 0, 1, 1),
        colorInicio: Colors.white,
        colorMedio: Colors.white,
        colorFin: Colors.white,
        fondoVertical: false,
        fondoLiso: false,
      );

      expect(
        TinaImagenCompleta.modoPara(foto: foto, aspectoCaja: 0.8),
        ModoFoto.llenar,
        reason: 'rellenarla se notaría',
      );
    });

    test('en un marco cuadrado también se protege al producto', () {
      expect(
        modo(0.75, const Rect.fromLTRB(0, 0, 1, 1), caja: 1),
        ModoFoto.entera,
      );
      expect(
        modo(0.75, const Rect.fromLTRB(0.1, 0.3, 0.9, 0.7), caja: 1),
        ModoFoto.llenar,
      );
    });
  });

  testWidgets('si la foto no carga, no falla ni dibuja nada raro', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Center(
          child: SizedBox(
            width: 180,
            height: 200,
            child: TinaImagenCompleta(
              url: 'https://ejemplo.test/no-existe.jpg',
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    expect(tester.takeException(), isNull);
    expect(find.byType(TinaImagenCompleta), findsOneWidget);
  });
}
