import 'system_tray_model.dart';

class TrayPlatform {
  Future<void> configure({
    required String iconPath,
    required String tooltip,
    required List<TrTrayMenuItem> items,
  }) async {}

  Future<void> dispose() async {}
}
