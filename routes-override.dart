// Fix route mount ordering for dart_frog build on Linux.
// dart_frog_cli relies on filesystem directory iteration order when generating
// mount() calls. On Linux (ext4), this order is non-deterministic, which can
// cause '/' to be mounted before '/api/blogs', breaking routing.
// This script reorders mounts so longer (more specific) paths come first.
import 'dart:io';

void main() {
  final file = File('build/bin/server.dart');
  if (!file.existsSync()) {
    print('ERROR: build/bin/server.dart not found');
    exit(1);
  }

  var source = file.readAsStringSync();

  // Find buildRootHandler function
  final fnStart = source.indexOf('Handler buildRootHandler()');
  if (fnStart == -1) {
    print('WARN: buildRootHandler() not found, skipping');
    return;
  }

  // Find the function body boundaries
  final bodyStart = source.indexOf('{', fnStart);
  var braceCount = 0;
  var fnEnd = -1;
  for (var i = bodyStart; i < source.length; i++) {
    if (source[i] == '{') braceCount++;
    if (source[i] == '}') {
      braceCount--;
      if (braceCount == 0) {
        fnEnd = i;
        break;
      }
    }
  }

  if (fnEnd == -1) {
    print('ERROR: Could not find end of buildRootHandler()');
    exit(1);
  }

  final fnBody = source.substring(bodyStart, fnEnd + 1);

  // Extract all ..mount() calls
  final mountRegex = RegExp(r"""\.\.(mount\('[^']*'.*?\)\))""");
  final matches = mountRegex.allMatches(fnBody).toList();

  if (matches.isEmpty) {
    print('WARN: No mount() calls found');
    return;
  }

  final originalMounts = matches.map((m) => m.group(0)!).toList();

  // Extract path from each mount and sort by length (longest first)
  final pathRegex = RegExp(r"mount\('([^']*)'");
  final sortedMounts = List<String>.from(originalMounts);
  sortedMounts.sort((a, b) {
    final pathA = pathRegex.firstMatch(a)?.group(1) ?? '';
    final pathB = pathRegex.firstMatch(b)?.group(1) ?? '';
    // Sort by path length descending (most specific first)
    // If same length, sort alphabetically
    final lengthCompare = pathB.length.compareTo(pathA.length);
    return lengthCompare != 0 ? lengthCompare : pathA.compareTo(pathB);
  });

  // Check if already in correct order
  var needsFix = false;
  for (var i = 0; i < originalMounts.length; i++) {
    if (originalMounts[i] != sortedMounts[i]) {
      needsFix = true;
      break;
    }
  }

  if (!needsFix) {
    print('✓ Route order is already correct');
    return;
  }

  // Replace mounts with placeholders, then replace with sorted mounts
  var newBody = fnBody;
  for (var i = 0; i < originalMounts.length; i++) {
    newBody = newBody.replaceFirst(originalMounts[i], '<<__MOUNT_PLACEHOLDER_${i}__>>');
  }
  for (var i = 0; i < sortedMounts.length; i++) {
    newBody = newBody.replaceFirst('<<__MOUNT_PLACEHOLDER_${i}__>>', sortedMounts[i]);
  }

  // Write back
  source = source.substring(0, bodyStart) + newBody + source.substring(fnEnd + 1);

  // NEW FIX: Swap StaticFileHandler and buildRootHandler order
  // From: Cascade().add(createStaticFileHandler()).add(buildRootHandler())
  // To:   Cascade().add(buildRootHandler()).add(createStaticFileHandler())
  if (source.contains('.add(createStaticFileHandler()).add(buildRootHandler())')) {
    source = source.replaceFirst(
      '.add(createStaticFileHandler()).add(buildRootHandler())',
      '.add(buildRootHandler()).add(createStaticFileHandler())'
    );
    print('✓ Swapped StaticFileHandler and buildRootHandler order (Priority: Router > Static)');
  }

  file.writeAsStringSync(source);

  print('✓ Fixed route mount order:');
  for (final mount in sortedMounts) {
    final path = pathRegex.firstMatch(mount)?.group(1) ?? '?';
    print('  mount(\'$path\', ...)');
  }
}
