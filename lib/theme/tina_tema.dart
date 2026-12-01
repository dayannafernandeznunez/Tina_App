import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Colores de Tina: naranja, rosado y blanco. Nada café: los textos son casi
/// negros con un toque rosado.
class TinaColores {
  TinaColores._();

  static const Color naranja = Color(0xFFFF6A00);
  static const Color naranjaHover = Color(0xFFFF7A1A);
  static const Color rojo = Color(0xFFD81E45);
  static const Color rosa = Color(0xFFE8566C);

  /// Líneas y bordes finos: rosado suave (antes dorado).
  static const Color dorado = Color(0xFFF2C9CF);
  static const Color tinta = Color(0xFF2B1A22);

  /// Texto secundario: gris rosado (antes era café).
  static const Color marron = Color(0xFF94707B);
  static const Color durazno = Color(0xFFFFD2A0);
  static const Color melocoton = Color(0xFFFFE4E1);

  /// Fondo de las pantallas: blanco. La identidad va en los bordes.
  static const Color crema = Color(0xFFFFFFFF);
  static const Color cremaBarra = Color(0xFFFFFFFF);
  static const Color cremaCampo = Color(0xFFFFFFFF);
  static const Color cremaSuave = Color(0xFFFFF4F2);
  static const Color cremaHover = Color(0xFFFFEAE6);
  static const Color blanco = Color(0xFFFFFFFF);

  // Estilo del carrusel de la feria: naranja plano, manchas rosadas y coral.
  static const Color rosaClaro = Color(0xFFF58AA0);
  static const Color rosaFuerte = Color(0xFFD8416A);
  static const Color coral = Color(0xFFE8452C);

  /// Fondo de los campos de texto y de las pastillas: rosado muy suave.
  static const Color campo = Color(0xFFFFF1EE);
  static const Color campoHover = Color(0xFFFFE6E1);
}

/// El sello de Tina: el degradado rosado → naranja de los bordes, las franjas
/// y los botones principales.
class TinaDegradado {
  TinaDegradado._();

  static const LinearGradient horizontal = LinearGradient(
    colors: [TinaColores.rosa, TinaColores.naranja],
  );

  static const LinearGradient diagonal = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [TinaColores.rosa, TinaColores.naranja],
  );

  /// El relleno de los espacios sin foto: durazno y rosado muy suaves.
  static const LinearGradient vacio = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFF4F2), Color(0xFFFFE7DA)],
  );

  /// Grosores de los bordes con degradado. No todos miden lo mismo: cuanto más
  /// grande es la pieza, más grueso es su borde, y lo que va dentro de otro
  /// marco no lleva borde propio.
  static const double bordeGrande = 6; // fotos grandes (portada, detalle)
  static const double bordeMedio = 4; // tarjetas, colecciones, banners
  static const double bordeFino = 2.5; // miniaturas y bloques anchos
  static const double borde = bordeMedio;
}

/// Tipografía de Tina: Bricolage Grotesque (pesos 500 y 800) y, para los
/// titulares, Instrument Serif en cursiva.
class TinaTipografia {
  TinaTipografia._();

  /// Se pone en `false` en las pruebas para no descargar fuentes.
  static bool usarFuenteWeb = true;

  static TextStyle estilo({
    double tamano = 16,
    FontWeight peso = FontWeight.w500,
    Color color = TinaColores.tinta,
    double? espaciado,
    double? altura,
  }) {
    final base = TextStyle(
      fontSize: tamano,
      fontWeight: peso,
      color: color,
      letterSpacing: espaciado,
      height: altura,
    );
    return usarFuenteWeb
        ? GoogleFonts.bricolageGrotesque(textStyle: base)
        : base;
  }

  static TextStyle serif({
    double tamano = 32,
    Color color = TinaColores.tinta,
    double? altura,
  }) {
    final base = TextStyle(
      fontSize: tamano,
      color: color,
      fontStyle: FontStyle.italic,
      height: altura,
    );
    return usarFuenteWeb ? GoogleFonts.instrumentSerif(textStyle: base) : base;
  }
}

/// Tema general de la app.
class TinaTema {
  TinaTema._();

  static ThemeData crear() {
    final esquema = ColorScheme.fromSeed(
      seedColor: TinaColores.naranja,
      primary: TinaColores.naranja,
      secondary: TinaColores.rojo,
      surface: TinaColores.crema,
    );
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: esquema,
      scaffoldBackgroundColor: TinaColores.crema,
    );
    // La fuente se aplica en cada componente con TinaTipografia.estilo, así
    // que el tema solo fija el color del texto.
    return base.copyWith(
      textTheme: base.textTheme.apply(
        bodyColor: TinaColores.tinta,
        displayColor: TinaColores.tinta,
      ),
    );
  }
}
