import 'dart:io';

void main() {
  const minimum = 75;
  var total = 0;
  var hit = 0;
  var include = false;
  for (final line in File('coverage/lcov.info').readAsLinesSync()) {
    if (line.startsWith('SF:')) {
      include =
          !line.endsWith('.freezed.dart') &&
          !line.endsWith('.g.dart') &&
          !line.contains('app_localizations');
    } else if (include && line.startsWith('DA:')) {
      total++;
      if (int.parse(line.split(',')[1]) > 0) hit++;
    }
  }
  if (total == 0) throw StateError('No application lines in coverage report');
  final percent = 100 * hit / total;
  stdout.writeln(
    'Covered $hit of $total lines (${percent.toStringAsFixed(2)}%). Minimum $minimum%.',
  );
  if (percent < minimum) exitCode = 1;
}
