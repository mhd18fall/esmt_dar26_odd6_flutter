import 'package:flutter/material.dart';

class ReleveQualite {
  final String id;
  final String forage;
  final double ph;
  final double turbidite;
  final DateTime date;

  // Le booléen potable est calculé dynamiquement (Normes OMS : pH [6.5 - 8.5])
  bool get isPotable => ph >= 6.5 && ph <= 8.5;

  ReleveQualite({
    required this.id,
    required this.forage,
    required this.ph,
    required this.turbidite,
    required this.date,
  });
}