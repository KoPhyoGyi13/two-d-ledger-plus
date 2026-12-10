import 'package:flutter/widgets.dart';
import 'app_settings.dart';

class SettingsScope extends InheritedNotifier<AppSettings> {
  const SettingsScope(
      {super.key, required AppSettings settings, required super.child})
      : super(notifier: settings);

  static AppSettings of(BuildContext context) {
    final s = context.dependOnInheritedWidgetOfExactType<SettingsScope>();
    return s!.notifier!;
  }
}
