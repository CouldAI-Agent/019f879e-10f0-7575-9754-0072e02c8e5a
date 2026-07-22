import 'package:flutter/material.dart';

class SlideElement {
  final String id;
  String text;
  Offset position;
  double fontSize;
  Color color;

  SlideElement({
    required this.id,
    this.text = 'New Text',
    this.position = const Offset(50, 50),
    this.fontSize = 24.0,
    this.color = Colors.black,
  });
}

class Slide {
  final String id;
  final List<SlideElement> elements;
  Color backgroundColor;

  Slide({
    required this.id,
    List<SlideElement>? elements,
    this.backgroundColor = Colors.white,
  }) : elements = elements ?? [];
}
