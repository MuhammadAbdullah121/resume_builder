import 'dart:io';
import 'dart:html' as html if (dart.library.io) 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;

class PlatformUtils {
static void downloadFile(List<int> bytes, String fileName) {
if (kIsWeb) {
// Web download
final blob = html.Blob([bytes], 'application/pdf');
final url = html.Url.createObjectUrlFromBlob(blob);

final anchor = html.AnchorElement(href: url)
..setAttribute('download', fileName)
..style.display = 'none';

html.document.body?.children.add(anchor);
anchor.click();
html.document.body?.children.remove(anchor);

html.Url.revokeObjectUrl(url);
} else {
// Mobile - handled by path_provider
// This is just a placeholder for mobile
}
}

static bool get isWeb => kIsWeb;
static bool get isMobile => !kIsWeb && (Platform.isAndroid || Platform.isIOS);
static bool get isDesktop => !kIsWeb && (Platform.isWindows || Platform.isMacOS || Platform.isLinux);
}