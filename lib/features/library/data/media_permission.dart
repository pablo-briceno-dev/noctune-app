import 'dart:io';

import 'package:permission_handler/permission_handler.dart';

/// Android 13+ usa READ_MEDIA_AUDIO; versiones anteriores, READ_EXTERNAL_STORAGE.
/// Se piden ambas y basta con que una quede concedida.
Future<bool> ensureMediaPermission() async {
  if (!Platform.isAndroid) return true;
  final statuses = await [Permission.audio, Permission.storage].request();
  return statuses.values.any((s) => s.isGranted || s.isLimited);
}
