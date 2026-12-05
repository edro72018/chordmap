import 'package:flutter_test/flutter_test.dart';
import 'package:acorde/music.dart';
import 'package:acorde/main.dart';

void main() {
  test('Recognizes every template in all twelve keys', () {
    for (final type in chordTypes) {
      for (var root = 0; root < 12; root++) {
        final result = identifyChord(type.intervals.map((i) => 48 + root + i));
        expect(result.any((m) => m.root == root && m.type == type), isTrue);
      }
    }
  });
  test('Uses real bass, ignores order and octave duplicates', () {
    expect(identifyChord([72, 67, 64, 76]).first.symbol, 'C/E');
    expect(identifyChord([67, 60, 64, 72]).first.symbol, 'C');
  });
  test('Preserves ambiguity and added notes', () {
    final matches = identifyChord([57, 60, 64, 67]);
    expect(matches.first.symbol, 'Am7');
    expect(matches.map((m) => m.symbol), contains('C6/A'));
    expect(identifyChord([60, 64, 67, 74]).first.symbol, 'Cadd9');
  });
  test('Does not invent names for unknown selections', () {
    for (final notes in [
      <int>[],
      [60],
      [60, 72],
      [60, 61, 64, 67],
    ]) {
      expect(identifyChord(notes), isEmpty);
    }
  });
  test('Guitar handles open and muted strings and inversions', () {
    expect(guitarNotes([null, null, null, null, null, null]), isEmpty);
    expect(identifyChord(guitarNotes([0, 1, 0, 2, 3, null])).first.symbol, 'C');
    expect(identifyChord(guitarNotes([0, 1, 0, 2, 3, 0])).first.symbol, 'C/E');
  });
  testWidgets('Demo can clear notes and change instruments', (tester) async {
    await tester.pumpWidget(const AcordeApp());
    expect(find.text('Do mayor'), findsWidgets);
    await tester.tap(find.text('Limpiar'));
    await tester.pump();
    expect(find.text('Todo empieza con una nota'), findsOneWidget);
    await tester.tap(find.text('Guitarra'));
    await tester.pump();
    expect(find.text('Tu diapasón'), findsOneWidget);
  });
}
