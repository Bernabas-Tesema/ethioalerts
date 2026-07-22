import 'package:hive_flutter/hive_flutter.dart';

final class LocalStorage {
  static const alertsBox = 'alerts';
  static const settingsBox = 'settings';
  static const sessionBox = 'session';

  static Future<void> initialize() async {
    await Hive.initFlutter();
    await Future.wait([
      Hive.openBox<dynamic>(alertsBox),
      Hive.openBox<dynamic>(settingsBox),
      Hive.openBox<dynamic>(sessionBox),
    ]);
  }

  static Box<dynamic> get alerts => Hive.box<dynamic>(alertsBox);
  static Box<dynamic> get settings => Hive.box<dynamic>(settingsBox);
  static Box<dynamic> get session => Hive.box<dynamic>(sessionBox);
}
