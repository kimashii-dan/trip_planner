import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsNotifier extends ChangeNotifier {
  SettingsNotifier(
    this._prefs, {
    this._directory = getApplicationDocumentsDirectory,
  });

  static const regions = [
    'Africa',
    'Americas',
    'Antarctic',
    'Asia',
    'Europe',
    'Oceania',
  ];

  final SharedPreferences _prefs;
  final Future<Directory> Function() _directory;

  bool get darkMode => _prefs.getBool('darkMode') ?? false;
  String get region => _prefs.getString('region') ?? 'Europe';
  String? get photoPath => _prefs.getString('photoPath');

  Future<void> setDarkMode(bool value) async {
    await _prefs.setBool('darkMode', value);
    notifyListeners();
  }

  Future<void> setRegion(String value) async {
    await _prefs.setString('region', value);
    notifyListeners();
  }

  Future<void> savePhoto(String pickedPath) async {
    final directory = await _directory();
    final name = 'profile_${DateTime.now().millisecondsSinceEpoch}.jpg';
    final saved = await File(pickedPath).copy('${directory.path}/$name');
    if (photoPath case final old?) {
      final oldFile = File(old);
      if (await oldFile.exists()) await oldFile.delete();
    }
    await _prefs.setString('photoPath', saved.path);
    notifyListeners();
  }
}
