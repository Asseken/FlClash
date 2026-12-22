import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;

import 'file.dart';
import 'path.dart';
import 'snowflake.dart';

class BackgroundImageHelper {
  static BackgroundImageHelper? _instance;

  BackgroundImageHelper._internal();

  factory BackgroundImageHelper() {
    _instance ??= BackgroundImageHelper._internal();
    return _instance!;
  }

  static const _imageExtensions = {'.png', '.jpg', '.jpeg', '.webp', '.bmp'};

  /// The stored images live in the background directory; the settings list is
  /// only a cache of it. Reading the directory keeps images that were added
  /// before a reinstall, or whose settings entry was lost, visible again.
  Future<List<String>> listImages() async {
    final dirPath = await appPath.backgroundDirPath;
    final dir = Directory(dirPath);
    if (!await dir.exists()) {
      return [];
    }
    final paths = <String>[];
    await for (final entity in dir.list()) {
      if (entity is! File) continue;
      if (!_imageExtensions.contains(p.extension(entity.path).toLowerCase())) {
        continue;
      }
      paths.add(entity.path);
    }
    return paths..sort();
  }

  Future<String> persistImage(String sourcePath) async {
    final sourceFile = File(sourcePath);
    if (!await sourceFile.exists()) {
      throw FileSystemException('Background image does not exist', sourcePath);
    }
    final dirPath = await appPath.backgroundDirPath;
    await Directory(dirPath).create(recursive: true);
    // Uploads name a fresh file every time, so the same picture picked twice
    // would pile up. Reuse the stored copy when one already has these bytes.
    final sourceBytes = await sourceFile.readAsBytes();
    final existing = await listImages();
    for (final path in existing) {
      final file = File(path);
      if (await file.length() != sourceBytes.length) {
        continue;
      }
      if (sha256.convert(sourceBytes) ==
          sha256.convert(await file.readAsBytes())) {
        return path;
      }
    }
    final destinationPath = p.join(
      dirPath,
      'background_${snowflake.id}${p.extension(sourcePath)}',
    );
    await sourceFile.copy(destinationPath);
    return destinationPath;
  }

  Future<void> deleteImage(String imagePath) async {
    final dirPath = await appPath.backgroundDirPath;
    if (!p.isWithin(dirPath, imagePath)) {
      return;
    }
    await File(imagePath).safeDelete();
  }
}

final backgroundHelper = BackgroundImageHelper();
