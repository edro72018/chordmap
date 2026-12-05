const noteNames = [
  'Do',
  'Do♯',
  'Re',
  'Mi♭',
  'Mi',
  'Fa',
  'Fa♯',
  'Sol',
  'La♭',
  'La',
  'Si♭',
  'Si',
];
const letters = [
  'C',
  'C♯',
  'D',
  'E♭',
  'E',
  'F',
  'F♯',
  'G',
  'A♭',
  'A',
  'B♭',
  'B',
];
String noteName(int midi) => noteNames[midi % 12];
String octaveName(int midi) => '${noteName(midi)}${midi ~/ 12 - 1}';

class ChordType {
  final String quality, suffix;
  final List<int> intervals;
  const ChordType(this.quality, this.suffix, this.intervals);
}

const chordTypes = [
  ChordType('mayor', '', [0, 4, 7]),
  ChordType('menor', 'm', [0, 3, 7]),
  ChordType('disminuido', 'dim', [0, 3, 6]),
  ChordType('aumentado', '+', [0, 4, 8]),
  ChordType('suspendido segunda', 'sus2', [0, 2, 7]),
  ChordType('suspendido cuarta', 'sus4', [0, 5, 7]),
  ChordType('séptima dominante', '7', [0, 4, 7, 10]),
  ChordType('mayor séptima', 'maj7', [0, 4, 7, 11]),
  ChordType('menor séptima', 'm7', [0, 3, 7, 10]),
  ChordType('menor con séptima mayor', 'm(maj7)', [0, 3, 7, 11]),
  ChordType('semidisminuido', 'm7♭5', [0, 3, 6, 10]),
  ChordType('séptima disminuida', 'dim7', [0, 3, 6, 9]),
  ChordType('sexta', '6', [0, 4, 7, 9]),
  ChordType('menor sexta', 'm6', [0, 3, 7, 9]),
  ChordType('con novena añadida', 'add9', [0, 2, 4, 7]),
  ChordType('menor con novena añadida', 'm(add9)', [0, 2, 3, 7]),
  ChordType('con cuarta añadida', 'add11', [0, 4, 5, 7]),
  ChordType('novena dominante', '9', [0, 2, 4, 7, 10]),
  ChordType('mayor novena', 'maj9', [0, 2, 4, 7, 11]),
  ChordType('menor novena', 'm9', [0, 2, 3, 7, 10]),
  ChordType('quinta', '5', [0, 7]),
];

class ChordMatch {
  final int root, bass;
  final ChordType type;
  const ChordMatch(this.root, this.bass, this.type);
  bool get inverted => root != bass;
  String get symbol =>
      '${letters[root]}${type.suffix}${inverted ? '/${letters[bass]}' : ''}';
  String get name => '${noteNames[root]} ${type.quality}';
  String get position => inverted
      ? 'Bajo en ${noteNames[bass]} · inversión'
      : 'Posición fundamental';
}

/// Exact pitch-class matching; the lowest MIDI note determines the bass.
List<ChordMatch> identifyChord(Iterable<int> notes) {
  if (notes.isEmpty) return [];
  final sorted = notes.toList()..sort();
  final pitches = sorted.map((n) => n % 12).toSet();
  final bass = sorted.first % 12;
  final matches = <ChordMatch>[];
  for (final root in pitches) {
    final relative = pitches.map((n) => (n - root) % 12).toSet();
    for (final type in chordTypes) {
      if (relative.length == type.intervals.length &&
          relative.containsAll(type.intervals)) {
        matches.add(ChordMatch(root, bass, type));
      }
    }
  }
  matches.sort((a, b) {
    final bassOrder = (a.inverted ? 1 : 0).compareTo(b.inverted ? 1 : 0);
    if (bassOrder != 0) return bassOrder;
    final typeOrder = chordTypes
        .indexOf(a.type)
        .compareTo(chordTypes.indexOf(b.type));
    return typeOrder != 0 ? typeOrder : a.root.compareTo(b.root);
  });
  return matches;
}

// Highest string first, matching the visual guitar diagram.
const guitarTuning = [64, 59, 55, 50, 45, 40];
List<int> guitarNotes(List<int?> frets) => [
  for (var i = 0; i < 6; i++)
    if (frets[i] != null) guitarTuning[i] + frets[i]!,
];
