import 'package:flutter/material.dart';

class Credit {
  final String category;
  final double value;
  final Color color;

  Credit(this.category, this.value, this.color);
}

final List<Credit> chartData = [
  Credit('Uso', 1.04, Color.fromRGBO(0, 136, 254, 1)),
  Credit('Límite', 25.0 - 1.04, Color.fromRGBO(0, 196, 159, 1)),
];
