import 'dart:convert';

import 'package:flutter/services.dart';

import 'models.dart';

class HolidayCalendar {
  const HolidayCalendar(this.name, this.days);

  final String name;
  final Map<String, String> days;

  static const milan = 'IT-MI';

  static Future<Map<String, HolidayCalendar>> load() async {
    final source = await rootBundle.loadString('assets/holidays.json');
    final locations = jsonDecode(source) as Map<String, dynamic>;
    return locations.map(
      (id, data) => MapEntry(
        id,
        HolidayCalendar(
          data['name'] as String,
          Map<String, String>.from(data['days'] as Map),
        ),
      ),
    );
  }
}

class CustomHoliday {
  const CustomHoliday(this.name, this.date, {this.annual = false});

  final String name;
  final DateTime date;
  final bool annual;

  bool occursOn(DateTime day) =>
      date.month == day.month &&
      date.day == day.day &&
      (annual || date.year == day.year);

  Map<String, dynamic> toJson() => {
    'name': name,
    'date': isoDate(date),
    'annual': annual,
  };

  factory CustomHoliday.fromJson(Map<String, dynamic> json) => CustomHoliday(
    json['name'] as String,
    parseIsoDate(json['date'] as String),
    annual: json['annual'] as bool? ?? false,
  );
}
