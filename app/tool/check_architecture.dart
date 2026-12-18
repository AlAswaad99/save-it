import 'dart:io';

// Run from app/. Resolve relative and package imports before comparing layers.
void main() {
  final root = Directory('lib').absolute.uri;
  final directives = RegExp(
    r'''^\s*(?:import|export)\s+['"]([^'"]+)['"]''',
    multiLine: true,
  );
  for (final file in Directory(
    'lib/features',
  ).listSync(recursive: true).whereType<File>()) {
    if (!file.path.endsWith('.dart') ||
        file.path.endsWith('.freezed.dart') ||
        file.path.endsWith('.g.dart')) {
      continue;
    }
    final layer = file.uri.pathSegments.reversed
        .skip(1)
        .firstWhere(
          const {'domain', 'data', 'application', 'presentation'}.contains,
          orElse: () => '',
        );
    final source = file.readAsStringSync();
    void fail(String reason) {
      stderr.writeln('${file.path} $reason');
      exitCode = 1;
    }

    if (layer == 'data' &&
        RegExp(r'extends\s+(?:Async)?Notifier\s*<').hasMatch(source)) {
      fail('Place Riverpod controllers in application.');
    }
    if (RegExp(
      r'^class (?:Fake|Fixed)\w+ implements ',
      multiLine: true,
    ).hasMatch(source)) {
      fail('Place test doubles in test/fakes.');
    }
    for (final match in directives.allMatches(source)) {
      final uri = match[1]!;
      final target = uri.startsWith('package:save_it/')
          ? root.resolve(uri.substring('package:save_it/'.length))
          : file.absolute.uri.resolve(uri);
      final segments = target.toString().startsWith(root.toString())
          ? target.pathSegments.skip(root.pathSegments.length - 1)
          : target.pathSegments;
      final forbidden = switch (layer) {
        'domain' => const {
          'data',
          'application',
          'presentation',
          'flutter',
          'flutter_riverpod',
          'supabase_flutter',
        },
        'data' => const {'application', 'presentation'},
        'application' => const {'presentation'},
        'presentation' => const {'supabase_flutter', 'supabase'},
        _ => const <String>{},
      };
      if (segments.any(forbidden.contains)) {
        fail('Unexpected $layer dependency on $uri');
      }
    }
  }
}
