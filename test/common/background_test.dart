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

  test(
    'lists the images stored in the directory, ignoring other files',
    () async {
      final dir = await appPath.backgroundDirPath;
      final source = File(p.join(root.path, 'listed.png'));
      await source.writeAsBytes([9, 9, 9]);
      final storedPath = await backgroundHelper.persistImage(source.path);
      final note = File(p.join(dir, 'notes.txt'));
      await note.writeAsString('not an image');

      final listed = await backgroundHelper.listImages();

      expect(listed, contains(storedPath));
      expect(listed, isNot(contains(note.path)));

      await backgroundHelper.deleteImage(storedPath);
      await note.delete();
    },
  );

  test('reuses the stored copy when the same image is added twice', () async {
    final first = File(p.join(root.path, 'first.png'));
    await first.writeAsBytes([4, 5, 6]);
    final second = File(p.join(root.path, 'second.png'));
    await second.writeAsBytes([4, 5, 6]);
    final other = File(p.join(root.path, 'other.png'));
    await other.writeAsBytes([7, 8, 9]);

    final firstStored = await backgroundHelper.persistImage(first.path);
    final secondStored = await backgroundHelper.persistImage(second.path);
    final otherStored = await backgroundHelper.persistImage(other.path);

    expect(secondStored, firstStored);
    expect(otherStored, isNot(firstStored));

    await backgroundHelper.deleteImage(firstStored);
    await backgroundHelper.deleteImage(otherStored);
  });
}
