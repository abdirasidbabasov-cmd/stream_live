import 'package:flutter/material.dart';

class AppFilter {
  final String name;
  final Color? tint;
  final BlendMode blend;
  final List<double>? matrix;

  const AppFilter({
    required this.name,
    this.tint,
    this.blend = BlendMode.softLight,
    this.matrix,
  });
}

const List<AppFilter> streamFilters = [
  AppFilter(name: 'Оригинал'),
  AppFilter(
    name: 'Неон SL',
    tint: Color(0x5500F0FF),
    blend: BlendMode.overlay,
  ),
  AppFilter(
    name: 'Киберпанк',
    tint: Color(0x66FF2466),
    blend: BlendMode.softLight,
  ),
  AppFilter(
    name: 'Закат',
    tint: Color(0x55FF8F00),
    blend: BlendMode.softLight,
  ),
  AppFilter(
    name: 'Ч/Б Кино',
    matrix: [
      0.33, 0.59, 0.11, 0, 0,
      0.33, 0.59, 0.11, 0, 0,
      0.33, 0.59, 0.11, 0, 0,
      0,    0,    0,    1, 0,
    ],
  ),
  AppFilter(
    name: 'Холод',
    tint: Color(0x552979FF),
    blend: BlendMode.softLight,
  ),
  AppFilter(
    name: 'Бьюти ✨',
    tint: Color(0x33FFD1DC),
    blend: BlendMode.screen,
  ),
];

Widget applyStreamFilter(Widget child, int index) {
  if (index <= 0 || index >= streamFilters.length) return child;
  final f = streamFilters[index];
  Widget result = child;
  if (f.matrix != null) {
    result = ColorFiltered(
      colorFilter: ColorFilter.matrix(f.matrix!),
      child: result,
    );
  }
  if (f.tint != null) {
    result = ColorFiltered(
      colorFilter: ColorFilter.mode(f.tint!, f.blend),
      child: result,
    );
  }
  return result;
}
