import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// Lo que la tienda sabe de una foto: su forma, dónde está el producto y los
/// colores del fondo en sus orillas.
class AnalisisFoto {
  const AnalisisFoto({
    required this.aspecto,
    required this.objeto,
    required this.colorInicio,
    required this.colorMedio,
    required this.colorFin,
    required this.fondoVertical,
    this.fondoLiso = true,
  });

  /// Ancho / alto de la foto.
  final double aspecto;

  /// Dónde está el producto, de 0 a 1 en cada eje (izquierda, arriba, derecha,
  /// abajo).
  final Rect objeto;

  /// Colores del fondo en las orillas, de arriba a abajo (o de izquierda a
  /// derecha, si [fondoVertical] es falso), para rellenar lo que sobre.
  final Color colorInicio;
  final Color colorMedio;
  final Color colorFin;

  /// Si es verdadero, el relleno va a los lados (la foto es más angosta que el
  /// marco) y el fondo cambia de arriba a abajo.
  final bool fondoVertical;

  /// Si la orilla de la foto es de un solo color (como el fondo de un estudio).
  /// En una foto de ambiente, con personas o paisaje, no se puede rellenar sin
  /// que se note, así que esas siempre llenan el marco.
  final bool fondoLiso;

  /// Mira los píxeles de una foto (RGBA, [ancho] × [alto]) y arma el análisis.
  /// El producto es lo que tiene bordes marcados (cambios bruscos de color
  /// entre un píxel y el de al lado); así un fondo con degradado suave, como el
  /// de un estudio, no cuenta como producto. El fondo se toma de las esquinas.
  static AnalisisFoto? desdePixeles(
    Uint8List rgba,
    int ancho,
    int alto, {
    int umbral = 9,
  }) {
    if (ancho < 8 || alto < 8 || rgba.length < ancho * alto * 4) return null;

    (int, int, int) pixel(int x, int y) {
      final i = (y * ancho + x) * 4;
      return (rgba[i], rgba[i + 1], rgba[i + 2]);
    }

    Color promedio(int x0, int y0, int x1, int y1) {
      var r = 0, g = 0, b = 0, n = 0;
      for (var y = y0; y < y1; y++) {
        for (var x = x0; x < x1; x++) {
          final p = pixel(x, y);
          r += p.$1;
          g += p.$2;
          b += p.$3;
          n++;
        }
      }
      if (n == 0) return const Color(0xFFFFFFFF);
      return Color.fromARGB(255, r ~/ n, g ~/ n, b ~/ n);
    }

    // ¿La orilla es de un solo color? Se compara cada píxel del borde con el
    // promedio de las esquinas.
    const e = 5;
    final esquinas = [
      promedio(0, 0, e, e),
      promedio(ancho - e, 0, ancho, e),
      promedio(0, alto - e, e, alto),
      promedio(ancho - e, alto - e, ancho, alto),
    ];
    final fr =
        esquinas.fold(0, (s, c) => s + (c.r * 255).round()) ~/ esquinas.length;
    final fg =
        esquinas.fold(0, (s, c) => s + (c.g * 255).round()) ~/ esquinas.length;
    final fb =
        esquinas.fold(0, (s, c) => s + (c.b * 255).round()) ~/ esquinas.length;
    var orilla = 0, parecidos = 0;
    void mirar(int x, int y) {
      final p = pixel(x, y);
      final dif = math.max(
        (p.$1 - fr).abs(),
        math.max((p.$2 - fg).abs(), (p.$3 - fb).abs()),
      );
      orilla++;
      if (dif <= 32) parecidos++;
    }

    for (var x = 0; x < ancho; x++) {
      mirar(x, 0);
      mirar(x, alto - 1);
    }
    for (var y = 0; y < alto; y++) {
      mirar(0, y);
      mirar(ancho - 1, y);
    }
    final fondoLiso = orilla > 0 && parecidos / orilla >= 0.92;

    // El producto: donde hay bordes marcados.
    int cambio((int, int, int) a, (int, int, int) b) => math.max(
      (a.$1 - b.$1).abs(),
      math.max((a.$2 - b.$2).abs(), (a.$3 - b.$3).abs()),
    );
    final columnas = List<int>.filled(ancho, 0);
    final filas = List<int>.filled(alto, 0);
    for (var y = 0; y < alto - 1; y++) {
      for (var x = 0; x < ancho - 1; x++) {
        final p = pixel(x, y);
        final borde = math.max(
          cambio(p, pixel(x + 1, y)),
          cambio(p, pixel(x, y + 1)),
        );
        if (borde > umbral) {
          columnas[x]++;
          filas[y]++;
        }
      }
    }
    var x0 = ancho, x1 = -1, y0 = alto, y1 = -1;
    for (var x = 0; x < ancho; x++) {
      if (columnas[x] >= 2) {
        x0 = math.min(x0, x);
        x1 = math.max(x1, x);
      }
    }
    for (var y = 0; y < alto; y++) {
      if (filas[y] >= 2) {
        y0 = math.min(y0, y);
        y1 = math.max(y1, y);
      }
    }
    // Sin nada que se distinga: se toma la foto entera como producto.
    final objeto = x1 < 0 || y1 < 0
        ? const Rect.fromLTRB(0, 0, 1, 1)
        : Rect.fromLTRB(
            x0 / ancho,
            y0 / alto,
            (x1 + 1) / ancho,
            (y1 + 1) / alto,
          );

    // Los colores del fondo en las orillas, para rellenar sin franjas. Si la
    // foto es angosta (relleno a los lados) se miran las orillas izquierda y
    // derecha de arriba a abajo; si no, las de arriba y abajo de lado a lado.
    final aspecto = ancho / alto;
    const f = 3;
    Color lados(int desde, int hasta) {
      final a = promedio(0, desde, f, hasta);
      final b = promedio(ancho - f, desde, ancho, hasta);
      return Color.lerp(a, b, 0.5)!;
    }

    Color extremos(int desde, int hasta) {
      final a = promedio(desde, 0, hasta, f);
      final b = promedio(desde, alto - f, hasta, alto);
      return Color.lerp(a, b, 0.5)!;
    }

    final vertical = aspecto < 1;
    final tercio = vertical ? alto ~/ 8 : ancho ~/ 8;
    final medio = vertical ? alto ~/ 2 : ancho ~/ 2;
    return AnalisisFoto(
      aspecto: aspecto,
      objeto: objeto,
      fondoVertical: vertical,
      fondoLiso: fondoLiso,
      colorInicio: vertical ? lados(0, tercio) : extremos(0, tercio),
      colorMedio: vertical
          ? lados(medio - tercio ~/ 2, medio + tercio ~/ 2)
          : extremos(medio - tercio ~/ 2, medio + tercio ~/ 2),
      colorFin: vertical
          ? lados(alto - tercio, alto)
          : extremos(ancho - tercio, ancho),
    );
  }
}

/// Cómo se acomoda una foto en su marco.
enum ModoFoto {
  /// Llena todo el marco (se recorta lo que sobre, que es solo fondo).
  llenar,

  /// Se ve entera, con un fondo liso del color de la foto a los lados.
  entera,
}

/// Foto de un producto que **nunca se corta**.
///
/// Normalmente la foto llena el marco (se ve grande y limpia). Pero si el
/// marco le cortaría un pedazo al producto, la tienda lo nota y muestra la foto
/// entera, con un fondo liso del color de la foto a los lados.
///
/// Sirve para las fotos que sube la vendedora desde el panel: no importa si son
/// verticales, horizontales o cuadradas.
class TinaImagenCompleta extends StatefulWidget {
  const TinaImagenCompleta({super.key, required this.url, this.radio = 0});

  final String url;
  final double radio;

  /// Diferencia de forma (ancho/alto) por debajo de la cual no se rellena.
  static const double tolerancia = 0.04;

  /// Cuánto aire (como parte del marco) debe quedarle al producto por cada
  /// lado para considerar que no se corta.
  static const double aire = 0.03;

  /// Decide cómo se ve la foto en un marco de forma [aspectoCaja].
  static ModoFoto modoPara({
    required AnalisisFoto foto,
    required double aspectoCaja,
  }) {
    if ((foto.aspecto - aspectoCaja).abs() <= tolerancia) {
      return ModoFoto.llenar;
    }
    // Una foto de ambiente no se puede rellenar sin que se note: llena el marco.
    if (!foto.fondoLiso) return ModoFoto.llenar;

    // La parte de la foto que se vería si llena el marco (de 0 a 1).
    final Rect visible;
    if (foto.aspecto > aspectoCaja) {
      final ancho = aspectoCaja / foto.aspecto;
      visible = Rect.fromLTRB((1 - ancho) / 2, 0, (1 + ancho) / 2, 1);
    } else {
      final alto = foto.aspecto / aspectoCaja;
      visible = Rect.fromLTRB(0, (1 - alto) / 2, 1, (1 + alto) / 2);
    }
    final mx = visible.width * aire;
    final my = visible.height * aire;
    final dentro =
        foto.objeto.left >= visible.left + mx &&
        foto.objeto.right <= visible.right - mx &&
        foto.objeto.top >= visible.top + my &&
        foto.objeto.bottom <= visible.bottom - my;
    return dentro ? ModoFoto.llenar : ModoFoto.entera;
  }

  @override
  State<TinaImagenCompleta> createState() => _TinaImagenCompletaState();
}

class _TinaImagenCompletaState extends State<TinaImagenCompleta> {
  ImageStream? _flujo;
  ImageStreamListener? _oyente;
  AnalisisFoto? _analisis;

  @override
  void initState() {
    super.initState();
    _analizar();
  }

  @override
  void didUpdateWidget(TinaImagenCompleta anterior) {
    super.didUpdateWidget(anterior);
    if (anterior.url != widget.url) {
      _analisis = null;
      _analizar();
    }
  }

  /// Carga una versión chiquita de la foto (para que sea rápido) y la mira.
  void _analizar() {
    _soltar();
    final url = widget.url;
    final chica = ResizeImage(NetworkImage(url), width: 160);
    final flujo = chica.resolve(ImageConfiguration.empty);
    final oyente = ImageStreamListener((info, _) async {
      final datos = await info.image.toByteData(
        format: ui.ImageByteFormat.rawRgba,
      );
      if (datos == null || !mounted || widget.url != url) return;
      final analisis = AnalisisFoto.desdePixeles(
        datos.buffer.asUint8List(),
        info.image.width,
        info.image.height,
      );
      if (analisis != null) setState(() => _analisis = analisis);
    }, onError: (_, _) {});
    flujo.addListener(oyente);
    _flujo = flujo;
    _oyente = oyente;
  }

  void _soltar() {
    final flujo = _flujo;
    final oyente = _oyente;
    if (flujo != null && oyente != null) flujo.removeListener(oyente);
    _flujo = null;
    _oyente = null;
  }

  @override
  void dispose() {
    _soltar();
    super.dispose();
  }

  Widget _imagen(BoxFit ajuste) => Image.network(
    widget.url,
    fit: ajuste,
    width: double.infinity,
    height: double.infinity,
    frameBuilder: (context, hijo, cuadro, sincrona) {
      if (sincrona) return hijo;
      return AnimatedOpacity(
        opacity: cuadro == null ? 0 : 1,
        duration: const Duration(milliseconds: 250),
        child: hijo,
      );
    },
    errorBuilder: (context, error, pila) => const SizedBox.shrink(),
  );

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(widget.radio),
      child: LayoutBuilder(
        builder: (context, restricciones) {
          final foto = _analisis;
          final ancho = restricciones.maxWidth;
          final alto = restricciones.maxHeight;
          if (foto == null ||
              !ancho.isFinite ||
              !alto.isFinite ||
              ancho <= 0 ||
              alto <= 0) {
            return _imagen(BoxFit.cover);
          }
          final modo = TinaImagenCompleta.modoPara(
            foto: foto,
            aspectoCaja: ancho / alto,
          );
          if (modo == ModoFoto.llenar) return _imagen(BoxFit.cover);
          return DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: foto.fondoVertical
                    ? Alignment.topCenter
                    : Alignment.centerLeft,
                end: foto.fondoVertical
                    ? Alignment.bottomCenter
                    : Alignment.centerRight,
                colors: [foto.colorInicio, foto.colorMedio, foto.colorFin],
              ),
            ),
            child: _imagen(BoxFit.contain),
          );
        },
      ),
    );
  }
}
