import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

/// Uses the Android document picker for PDFs and preserves the PNG export path.
Future<String> saveExport(Uint8List bytes, String fileName) async {
  if (Platform.isAndroid && fileName.endsWith('.pdf')) {
    final temporary = await (await getTemporaryDirectory()).createTemp(
      'zengraph-export-',
    );
    try {
      final source = await File('${temporary.path}/practice.pdf')
          .writeAsBytes(bytes);
      final saved = await const MethodChannel(
        'zengraph/exports',
      ).invokeMethod<bool>('savePdf', {'path': source.path, 'name': fileName});
      return saved == true ? 'PDF guardado' : 'Exportación cancelada';
    } finally {
      await temporary.delete(recursive: true);
    }
  }
  final dir = await getApplicationDocumentsDirectory();
  final out = Directory('${dir.path}/ZenGraph/exports');
  if (!await out.exists()) {
    await out.create(recursive: true);
  }
  final file = File('${out.path}/$fileName');
  await file.writeAsBytes(bytes, flush: true);
  return file.path;
}
