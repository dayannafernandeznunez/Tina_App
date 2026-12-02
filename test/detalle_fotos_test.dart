import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tina_app/components/components.dart';
import 'package:tina_app/logic/vistas.dart';
import 'package:tina_app/models/models.dart';
import 'package:tina_app/pages/detalle_page.dart';
import 'package:tina_app/theme/tina_tema.dart';

/// Un producto con dos colores y varias fotos por color, como el Collar
/// Corazones de la tienda.
ProductoVista _collar() => ProductoVista(
  producto: const Producto(
    idProducto: 1,
    idCategoria: 1,
    nombre: 'Collar Corazones',
    descripcion: 'Collar de cristales con corazones brillantes.',
    tecnica: 'Cristales y corazones ensartados a mano',
    precio: 30000,
    activo: true,
  ),
  categoria: 'Collares',
  variantes: const [
    VarianteProducto(
      idVariante: 1,
      idProducto: 1,
      color: 'Blanco',
      talla: 'Única',
      stock: 3,
    ),
    VarianteProducto(
      idVariante: 2,
      idProducto: 1,
      color: 'Rojo',
      talla: 'Única',
      stock: 3,
    ),
  ],
  fotos: [for (var i = 1; i <= 6; i++) 'https://ejemplo.test/foto-$i.jpg'],
  fotosPorColor: {
    'blanco': [for (var i = 1; i <= 3; i++) 'https://ejemplo.test/b-$i.jpg'],
    'rojo': [for (var i = 1; i <= 3; i++) 'https://ejemplo.test/r-$i.jpg'],
  },
);

Future<void> _abrir(WidgetTester tester, Size tamano) async {
  TinaTipografia.usarFuenteWeb = false;
  tester.view.physicalSize = tamano;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: TinaTema.crear(),
      home: DetallePage(
        vista: _collar(),
        promociones: const [],
        color: 'Blanco',
        talla: 'Única',
        cantidad: 1,
        foto: 0,
        unidadesCarrito: 0,
        onAtras: () {},
        onCarrito: () {},
        onLogo: () {},
        onNav: (_) {},
        onColor: (_) {},
        onTalla: (_) {},
        onCantidad: (_) {},
        onFoto: (_) {},
        onAgregar: () {},
      ),
    ),
  );
  await tester.pump();
}

void main() {
  for (final ancho in [320.0, 360.0, 390.0, 430.0, 700.0]) {
    testWidgets('en ${ancho.toInt()} px la foto grande cabe en la pantalla', (
      tester,
    ) async {
      await _abrir(tester, Size(ancho, 900));

      // Sin errores de desborde.
      expect(tester.takeException(), isNull);

      // La foto grande, con sus márgenes, queda dentro de la pantalla.
      final foto = tester.getRect(find.byType(TinaFotoProducto));
      expect(foto.left, greaterThanOrEqualTo(0));
      expect(foto.right, lessThanOrEqualTo(ancho));
      expect(foto.width, greaterThan(150));

      // El marco tiene la misma forma que las fotos (9:10): se ven completas,
      // sin cortarles arriba ni abajo.
      final marco = tester.getRect(
        find
            .descendant(
              of: find.byType(TinaFotoProducto),
              matching: find.byType(AspectRatio),
            )
            .first,
      );
      expect(marco.width / marco.height, closeTo(0.9, 0.01));

      // Y las miniaturas empiezan dentro de la pantalla.
      final miniatura = tester.getRect(
        find.byKey(const ValueKey('miniatura-0')),
      );
      expect(miniatura.left, greaterThanOrEqualTo(0));
    });
  }
}
