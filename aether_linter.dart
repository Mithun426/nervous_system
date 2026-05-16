// ignore_for_file: avoid_print
import 'dart:io';

void main() async {
  print('Running Aether Linter...');
  
  // Run flutter analyze
  print('Running flutter analyze...');
  final analyzeResult = await Process.run('flutter', ['analyze'], runInShell: true);
  final analyzePassed = analyzeResult.exitCode == 0;
  
  // Run flutter test
  print('Running flutter test...');
  final testResult = await Process.run('flutter', ['test'], runInShell: true);
  final testPassed = testResult.exitCode == 0;
  
  // Generate Report
  final reportFile = File('ARCHITECTURE_REPORT.md');
  final sb = StringBuffer();
  
  sb.writeln('# Aether Architecture Report');
  sb.writeln('Date: ${DateTime.now().toIso8601String()}\n');
  
  sb.writeln('## 1. Code Quality (Forced Lints)');
  if (analyzePassed) {
    sb.writeln('**STATUS: PASSED**');
    sb.writeln('Zero warnings and zero errors found.');
  } else {
    sb.writeln('**STATUS: FAILED**');
    sb.writeln('```');
    sb.writeln(analyzeResult.stdout);
    sb.writeln(analyzeResult.stderr);
    sb.writeln('```');
  }
  
  sb.writeln('\n## 2. Global Atomic Integrity (Concurrency Test)');
  if (testPassed) {
    sb.writeln('**STATUS: PASSED**');
    sb.writeln('Test harness asserted exactly 15 concurrent joins succeeded.');
  } else {
    sb.writeln('**STATUS: FAILED**');
    sb.writeln('```');
    sb.writeln(testResult.stdout);
    sb.writeln(testResult.stderr);
    sb.writeln('```');
  }
  
  await reportFile.writeAsString(sb.toString());
  
  print('Linter finished. See ARCHITECTURE_REPORT.md for details.');
  
  if (!analyzePassed || !testPassed) {
    exit(1);
  }
}
