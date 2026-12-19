import 'dart:io';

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

  Future<String> persistImage(String sourcePath) async {
    final sourceFile = File(sourcePath);
    if (!await sourceFile.exists()) {
      throw FileSystemException('Background image does not exist', sourcePath);
    }
    final dirPath = await appPath.backgroundDirPath;
    await Directory(dirPath).create(recursive: true);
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
