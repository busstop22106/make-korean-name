import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Render the widget behind [boundaryKey] to a PNG file and share it
/// as an image. Used by every shareable card in the app. Returns
/// false when rendering or sharing fails. Never throws.
Future<bool> shareWidgetAsImage({
  required GlobalKey boundaryKey,
  required String fileName,
  required String text,
}) async {
  try {
    final boundary =
        boundaryKey.currentContext?.findRenderObject()
            as RenderRepaintBoundary?;
    if (boundary == null) return false;
    final image = await boundary.toImage(pixelRatio: 3);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    if (bytes == null) return false;
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/$fileName');
    await file.writeAsBytes(bytes.buffer.asUint8List());
    await SharePlus.instance.share(
      ShareParams(files: [XFile(file.path)], text: text),
    );
    return true;
  } catch (e) {
    debugPrint('shareWidgetAsImage failed: $e');
    return false;
  }
}
