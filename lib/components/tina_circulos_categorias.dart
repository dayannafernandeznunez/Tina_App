import 'package:flutter/material.dart';

import '../theme/tina_tema.dart';
import '../utils/adaptable.dart';
import 'estrella_tina.dart';
import 'tina_hover.dart';
import 'tina_imagen_red.dart';
import 'tina_marco.dart';

/// Una categoría para los círculos: su nombre y, si hay, una foto.
class ItemCategoria {
  const ItemCategoria({required this.nombre, this.foto});

  final String nombre;
  final String? foto;
}

/// Fila de categorías en círculos con el borde de Tina y la foto de un producto
/// de cada una. Se desliza de lado cuando no caben. [activa] es la categoría
/// elegida (`null` es "Todos"); [onTap] recibe `null` al tocar "Todos".
///
/// Con [sobreColor] los círculos van sobre una franja de color: borde y textos
/// blancos.
class TinaCirculosCategorias extends StatelessWidget {
  const TinaCirculosCategorias({
    super.key,
    required this.categorias,
    required this.onTap,
    this.activa,
    this.mostrarTodos = true,
    this.todosActivo = false,
    this.sobreColor = false,
    this.maximo,
  });

  /// Los círculos van sobre la cúpula de color del inicio.
  final bool sobreColor;

  /// Cuántos círculos mostrar como máximo (en celular, la cúpula muestra 3).
  final int? maximo;

  final List<ItemCategoria> categorias;
  final ValueChanged<String?> onTap;
  final String? activa;
  final bool mostrarTodos;

  /// Marca "Todos" como elegido (cuando se ven todos los productos).
  final bool todosActivo;

  @override
  Widget build(BuildContext context) {
    final grande = esEscritorio(context);
    final tamano = grande ? 112.0 : 86.0;
    final visibles = maximo == null
        ? categorias
        : categorias.take(maximo!).toList();
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: grande ? 26 : 14,
        children: [
          if (mostrarTodos)
            _Circulo(
              key: const ValueKey('chip-Todos'),
              nombre: 'Todos',
              tamano: tamano,
              activo: todosActivo,
              onTap: () => onTap(null),
            ),
          for (final c in visibles)
            _Circulo(
              key: ValueKey('chip-${c.nombre}'),
              nombre: c.nombre,
              foto: c.foto,
              tamano: tamano,
              activo: c.nombre == activa,
              sobreColor: sobreColor,
              onTap: () => onTap(c.nombre),
            ),
        ],
      ),
    );
  }
}

class _Circulo extends StatelessWidget {
  const _Circulo({
    super.key,
    required this.nombre,
    required this.tamano,
    required this.activo,
    required this.onTap,
    this.foto,
    this.sobreColor = false,
  });

  final String nombre;
  final String? foto;
  final bool sobreColor;
  final double tamano;
  final bool activo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: activo,
      label: nombre,
      excludeSemantics: true,
      onTap: onTap,
      child: TinaHover(
        builder: (context, encima) => GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: SizedBox(
            width: tamano + 8,
            child: Column(
              spacing: 8,
              children: [
                AnimatedScale(
                  scale: activo || encima ? 1.06 : 1,
                  duration: const Duration(milliseconds: 160),
                  child: SizedBox(
                    width: tamano,
                    height: tamano,
                    child: TinaMarco(
                      circulo: true,
                      grosor: sobreColor ? 5 : TinaDegradado.bordeFino + 0.5,
                      colorBorde: sobreColor ? TinaColores.blanco : null,
                      child: foto != null
                          ? TinaImagenRed(url: foto!, radio: tamano)
                          : DecoratedBox(
                              decoration: const BoxDecoration(
                                gradient: TinaDegradado.vacio,
                              ),
                              child: Center(
                                child: EstrellaTina(
                                  tamano: tamano * 0.26,
                                  color: activo
                                      ? TinaColores.naranja
                                      : TinaColores.durazno,
                                ),
                              ),
                            ),
                    ),
                  ),
                ),
                Text(
                  nombre,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TinaTipografia.estilo(
                    tamano: 13,
                    peso: FontWeight.w800,
                    color: sobreColor
                        ? TinaColores.blanco
                        : activo || encima
                        ? TinaColores.rosaFuerte
                        : TinaColores.tinta,
                    altura: 1.15,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
