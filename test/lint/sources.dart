import 'dart:io';

import 'package:path/path.dart' as p;

/// Relative path with forward slashes, so allow-lists written with `/` match on
/// Windows as well as POSIX.
String rel(String path) => p.posix.joinAll(p.split(p.relative(path)));

const sourceRoots = ['lib'];
const uiSourceRoots = [...sourceRoots, 'plugins/prism_ui/lib'];

List<FileSystemEntity> sourceEntities([List<String> roots = sourceRoots]) => [
  for (final root in roots) ...Directory(root).listSync(recursive: true),
];
