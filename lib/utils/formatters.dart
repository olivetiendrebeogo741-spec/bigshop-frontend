import 'package:flutter/material.dart';

Color orderStatusColor(String status) {
  switch (status) {
    case 'pending':
      return Colors.orange;
    case 'confirmed':
      return Colors.blue;
    case 'delivered':
      return Colors.green;
    default:
      return Colors.grey;
  }
}

String orderStatusShortLabel(String status) {
  switch (status) {
    case 'pending':
      return 'En attente';
    case 'confirmed':
      return 'Confirmee';
    case 'delivered':
      return 'Livree';
    default:
      return status;
  }
}

String formatAmount(double value) {
  final intValue = value.round();
  final digits = intValue.abs().toString();
  final buffer = StringBuffer();

  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(' ');
    buffer.write(digits[i]);
  }

  return intValue < 0 ? '-${buffer.toString()}' : buffer.toString();
}

const List<String> frenchMonthAbbreviations = [
  'janv.',
  'fevr.',
  'mars',
  'avr.',
  'mai',
  'juin',
  'juil.',
  'aout',
  'sept.',
  'oct.',
  'nov.',
  'dec.',
];

String formatDayLabel(String yyyyMMdd) {
  final date = DateTime.tryParse(yyyyMMdd);
  if (date == null) return yyyyMMdd;
  return '${date.day} ${frenchMonthAbbreviations[date.month - 1]}';
}

const List<String> frenchMonthNames = [
  'Janvier',
  'Fevrier',
  'Mars',
  'Avril',
  'Mai',
  'Juin',
  'Juillet',
  'Aout',
  'Septembre',
  'Octobre',
  'Novembre',
  'Decembre',
];

String formatMonthYearLabel(DateTime month) {
  return '${frenchMonthNames[month.month - 1]} ${month.year}';
}
