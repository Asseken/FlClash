import 'dart:io';

import 'package:fl_clash/common/common.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import '../helpers/app_paths.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory root;

  setUpAll(() async {
    root = Directory.systemTemp.createTempSync('background_test');
    await useAppPaths(root);
  });

  tearDownAll(() {
    if (root.existsSync()) {
      root.deleteSync(recursive: true);
    }
  });

  test(
    'persists and deletes images only inside the background directory',
    () async {
      final source = File(p.join(root.path, 'source.png'));
      await source.writeAsBytes([1, 2, 3]);

      final storedPath = await backgroundHelper.persistImage(source.path);

      expect(p.isWithin(await appPath.backgroundDirPath, storedPath), isTrue);
      expect(await File(storedPath).readAsBytes(), [1, 2, 3]);

      await backgroundHelper.deleteImage(storedPath);
      await backgroundHelper.deleteImage(source.path);

      expect(await File(storedPath).exists(), isFalse);
      expect(await source.exists(), isTrue);
    },
  );

  test('fails explicitly when the selected image no longer exists', () async {
    final missingPath = p.join(root.path, 'missing.png');

    await expectLater(
      backgroundHelper.persistImage(missingPath),
      throwsA(isA<FileSystemException>()),
    );
  });
}
