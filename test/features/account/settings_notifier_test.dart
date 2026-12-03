import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trip_planner/features/account/settings_notifier.dart';

void main() {
  test('settings survive a new notifier over the same preferences', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await SettingsNotifier(prefs).setDarkMode(true);
    await SettingsNotifier(prefs).setRegion('Asia');

    final reopened = SettingsNotifier(prefs);
    expect(reopened.darkMode, isTrue);
    expect(reopened.region, 'Asia');
  });
}
