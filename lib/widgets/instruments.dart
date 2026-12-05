import 'package:flutter/material.dart';
import '../music.dart';

const _green = Color(0xFF24755E);

class Piano extends StatelessWidget {
  final Set<int> selected;
  final ValueChanged<int> onSelect;
  const Piano({super.key, required this.selected, required this.onSelect});
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final width = constraints.maxWidth < 560 ? 560.0 : constraints.maxWidth;
      final keyWidth = width / 14;
      final whites = [
        for (var n = 60; n < 84; n++)
          if (![1, 3, 6, 8, 10].contains(n % 12)) n,
      ];
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SizedBox(
          width: width,
          height: 220,
          child: Stack(
            children: [
              for (var i = 0; i < whites.length; i++)
                Positioned(
                  left: i * keyWidth,
                  top: 0,
                  width: keyWidth,
                  height: 220,
                child: pianoKey(whites[i], false),
                ),
              for (var n = 60; n < 84; n++)
                if ([1, 3, 6, 8, 10].contains(n % 12))
                  Positioned(
                    left:
                        whites.where((w) => w < n).length * keyWidth -
                        keyWidth * .31,
                    top: 0,
                    width: keyWidth * .62,
                    height: 136,
                  child: pianoKey(n, true),
                  ),
            ],
          ),
        ),
      );
    },
  );
  Widget pianoKey(int midi, bool black) {
    final active = selected.contains(midi);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 1),
      child: Semantics(
        label: octaveName(midi),
        button: true,
        selected: active,
        child: Material(
          color: active
              ? (black ? _green : const Color(0xFFD9E9BA))
              : black
              ? const Color(0xFF293B36)
              : const Color(0xFFFAFBF7),
          shape: RoundedRectangleBorder(
            borderRadius: const BorderRadius.vertical(
              bottom: Radius.circular(7),
            ),
            side: BorderSide(
              color: black ? const Color(0xFF21352E) : const Color(0xFFD8DFD3),
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => onSelect(midi),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (active)
                  Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: black ? Colors.white : _green,
                      shape: BoxShape.circle,
                    ),
                  ),
                const SizedBox(height: 12),
                Text(
                  noteName(midi),
                  style: TextStyle(
                    color: black
                        ? const Color(0xFFD4DED5)
                        : active
                        ? _green
                        : const Color(0xFF879285),
                    fontSize: black ? 9 : 11,
                    fontWeight: active ? FontWeight.w700 : FontWeight.w400,
                  ),
                ),
                if (!black)
                  Text(
                    '${midi ~/ 12 - 1}',
                    style: const TextStyle(
                      fontSize: 8,
                      color: Color(0xFF9AA493),
                    ),
                  ),
                const SizedBox(height: 15),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class Guitar extends StatelessWidget {
  final List<int?> frets;
  final void Function(int, int?) onSelect;
  const Guitar({super.key, required this.frets, required this.onSelect});
  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: SizedBox(
      width: 720,
      child: Column(
        children: [
          Row(
            children: [
              const SizedBox(width: 44),
              for (var fret = 0; fret <= 12; fret++)
                SizedBox(
                  width: 52,
                  child: Center(
                    child: Text(
                      fret == 0 ? 'AL AIRE' : '$fret',
                      style: const TextStyle(
                        fontSize: 9,
                        color: Color(0xFF7D887F),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          for (var string = 0; string < 6; string++)
            Row(
              children: [
                SizedBox(
                  width: 44,
                  height: 37,
                  child: Tooltip(
                    message: 'Silenciar cuerda ${string + 1}',
                    child: TextButton(
                      onPressed: () => onSelect(string, null),
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        foregroundColor: frets[string] == null
                            ? _green
                            : Colors.grey,
                      ),
                      child: Text(
                        '${letters[guitarTuning[string] % 12]} ×',
                        style: const TextStyle(fontSize: 11),
                      ),
                    ),
                  ),
                ),
                for (var fret = 0; fret <= 12; fret++)
                  SizedBox(
                    width: 52,
                    height: 37,
                    child: Semantics(
                      button: true,
                      selected: frets[string] == fret,
                      label:
                          'Cuerda ${string + 1}, traste $fret, ${octaveName(guitarTuning[string] + fret)}',
                      child: Material(
                        color: fret == 0
                            ? const Color(0xFFF2F5ED)
                            : const Color(0xFFECE7DA),
                        child: InkWell(
                          onTap: () => onSelect(string, fret),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Positioned(
                                left: 0,
                                right: 0,
                                child: Container(
                                  height: 1 + string * .25,
                                  color: const Color(0xFFA6A99C),
                                ),
                              ),
                              Positioned(
                                right: 0,
                                top: 0,
                                bottom: 0,
                                child: Container(
                                  width: fret == 0 ? 3 : 2,
                                  color: const Color(0xFFC3C6B8),
                                ),
                              ),
                              if (frets[string] == fret)
                                Container(
                                  width: 29,
                                  height: 29,
                                  alignment: Alignment.center,
                                  decoration: const BoxDecoration(
                                    color: _green,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Text(
                                    noteName(guitarTuning[string] + fret),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 9,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          const SizedBox(height: 9),
          Row(
            children: [
              const SizedBox(width: 44),
              for (var fret = 0; fret <= 12; fret++)
                SizedBox(
                  width: 52,
                  child: Center(
                    child: Text(
                      [3, 5, 7, 9, 12].contains(fret)
                          ? (fret == 12 ? '••' : '•')
                          : '',
                      style: const TextStyle(
                        color: Color(0xFF9AA58D),
                        fontSize: 11,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    ),
  );
}
