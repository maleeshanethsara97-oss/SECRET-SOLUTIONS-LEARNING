import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:secret_solutions_learning/score.dart';

void main() {
  test('score', () => expect(score([{'a': 1}, {'a': 0}], {0: 1, 1: 1}), 50));
  test('content answers are valid', () {
    for (final c in jsonDecode(File('assets/courses.json').readAsStringSync())) {
      for (final q in c['quiz']) {
        expect(q['a'] < q['o'].length, true);
      }
    }
  });
}
