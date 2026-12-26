import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

final productPhotoServiceProvider = Provider<ProductPhotoService>(
  (_) => const ProductPhotoService(),
);

class ProductPhotoService {
  const ProductPhotoService();

  Future<String> persistPhoto(String sourcePath) async {
    final docsDirectory = await getApplicationDocumentsDirectory();
    final photoDirectory = Directory(p.join(docsDirectory.path, 'product_photos'));
    if (!await photoDirectory.exists()) {
      await photoDirectory.create(recursive: true);
    }
    final fileName = 'product_${DateTime.now().microsecondsSinceEpoch}.jpg';
    final destinationPath = p.join(photoDirectory.path, fileName);
    await File(sourcePath).copy(destinationPath);
    return destinationPath;
  }

  Future<void> deletePhoto(String? path) async {
    if (path == null || path.trim().isEmpty) return;
    try {
      final file = File(path);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {}
  }
}
