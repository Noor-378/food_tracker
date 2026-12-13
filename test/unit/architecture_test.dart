import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:food_tracker/app/localization/en_us.dart';

List<File> _dartFiles(String root) {
  final directory = Directory(root);
  if (!directory.existsSync()) return const [];
  return directory
      .listSync(recursive: true)
      .whereType<File>()
      .where((file) => file.path.endsWith('.dart') && !file.path.endsWith('.g.dart'))
      .toList();
}

String _relative(File file) => file.path.replaceAll('\\', '/');

void main() {
  final sourceFiles = _dartFiles('lib');
  final allProjectFiles = [
    ...sourceFiles,
    ..._dartFiles('test'),
    ..._dartFiles('integration_test'),
  ];

  test('source tree is discovered', () {
    expect(sourceFiles, isNotEmpty);
  });

  test('no reactive GetX state management is used anywhere in lib', () {
    final forbidden = <String, RegExp>{
      'Obx': RegExp(r'\bObx\s*\('),
      '.obs': RegExp(r'\.obs\b'),
      'Rx types': RegExp(r'\bRx(?:[A-Z]\w*|n)?\b'),
      'GetX<> builder': RegExp(r'\bGetX\s*<'),
      'ObxValue': RegExp(r'\bObxValue\b'),
    };
    final violations = <String>[];
    for (final file in sourceFiles) {
      final lines = file.readAsLinesSync();
      for (var index = 0; index < lines.length; index++) {
        for (final entry in forbidden.entries) {
          if (entry.value.hasMatch(lines[index])) {
            violations.add('${_relative(file)}:${index + 1} uses ${entry.key}');
          }
        }
      }
    }
    expect(violations, isEmpty);
  });

  test('views never create or register controllers themselves', () {
    final violations = <String>[];
    final pattern = RegExp(r'Get\.(put|lazyPut|putAsync|create)\s*[<(]');
    for (final file in sourceFiles.where((file) => _relative(file).contains('/views/'))) {
      final lines = file.readAsLinesSync();
      for (var index = 0; index < lines.length; index++) {
        if (pattern.hasMatch(lines[index])) {
          violations.add('${_relative(file)}:${index + 1}');
        }
      }
    }
    expect(violations, isEmpty);
  });

  test('every feature controller is registered by a binding', () {
    final controllerNames = <String>{};
    final declaration = RegExp(r'class\s+(\w+Controller)\s+extends\s+GetxController');
    for (final file in sourceFiles) {
      for (final match in declaration.allMatches(file.readAsStringSync())) {
        controllerNames.add(match.group(1)!);
      }
    }
    final bindingSources = sourceFiles
        .where((file) => RegExp(r'_bindings?\.dart$').hasMatch(file.path))
        .map((file) => file.readAsStringSync())
        .join('\n');
    final unregistered = controllerNames
        .where((name) => !RegExp('lazyPut<$name>').hasMatch(bindingSources))
        .toList();
    expect(controllerNames, isNotEmpty);
    expect(unregistered, isEmpty);
  });

  test('no explanatory comments exist in project source and tests', () {
    final commentLine = RegExp(r'^\s*(//|/\*|\*/|\*\s)');
    final commentedOutCode = RegExp(r'^\s*//\s*\S.*[,;{}()\[\]]\s*$');
    final trailingComment = RegExp(r'[;{}),]\s*//');
    final todo = RegExp(r'//\s*TODO\b');
    final violations = <String>[];
    for (final file in allProjectFiles) {
      final lines = file.readAsLinesSync();
      for (var index = 0; index < lines.length; index++) {
        final line = lines[index];
        if (todo.hasMatch(line)) continue;
        final explanatory = commentLine.hasMatch(line) && !commentedOutCode.hasMatch(line);
        if (explanatory || trailingComment.hasMatch(line)) {
          violations.add('${_relative(file)}:${index + 1}');
        }
      }
    }
    expect(violations, isEmpty);
  });

  test('every translation key used in lib exists in the English map', () {
    final usage = RegExp(r"'([a-z][a-z0-9_]*)'\.tr\b");
    final missing = <String>{};
    for (final file in sourceFiles) {
      for (final match in usage.allMatches(file.readAsStringSync())) {
        final key = match.group(1)!;
        if (!enUs.containsKey(key)) missing.add('$key in ${_relative(file)}');
      }
    }
    expect(missing, isEmpty);
  });
}
