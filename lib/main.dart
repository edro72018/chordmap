import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'music.dart';
import 'widgets/instruments.dart';

void main() => runApp(const AcordeApp());

class AcordeApp extends StatelessWidget {
  const AcordeApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'ChordMap · Explora tu sonido',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      textTheme: GoogleFonts.robotoTextTheme(),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 56),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          textStyle: GoogleFonts.roboto(
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          minimumSize: const Size(80, 68),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          iconSize: 22,
          textStyle: GoogleFonts.roboto(
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF24755E)),
    ),
    home: const Studio(),
  );
}

class Studio extends StatefulWidget {
  const Studio({super.key});
  @override
  State<Studio> createState() => _StudioState();
}

class _StudioState extends State<Studio> {
  bool guitar = false;
  final piano = <int>{60, 64, 67};
  List<int?> frets = [0, 1, 0, 2, 3, null];
  List<int> get notes => (guitar ? guitarNotes(frets) : piano.toList())..sort();

  void clear() => setState(() {
    if (guitar) {
      frets = List.filled(6, null);
    } else {
      piano.clear();
    }
  });

  void example(int index) => setState(() {
    if (guitar) {
      frets = [
        <int?>[0, 1, 0, 2, 3, null],
        <int?>[0, 1, 0, 2, 0, null],
        <int?>[0, 1, 0, 2, 3, 0],
      ][index];
    } else {
      piano
        ..clear()
        ..addAll(
          [
            [60, 64, 67],
            [69, 72, 76, 79],
            [64, 67, 72],
          ][index],
        );
    }
  });

  @override
  Widget build(BuildContext context) {
    final current = notes;
    final matches = identifyChord(current);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        leading: const Icon(Icons.graphic_eq_rounded),
        title: const Text('ChordMap'),
        backgroundColor: theme.colorScheme.surfaceContainer,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1200),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16),
                  Text(
                    'Descubre lo que suena.',
                    style: theme.textTheme.headlineLarge,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Elige un instrumento, marca tus notas y encuentra tu acorde.',
                    style: theme.textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 28),
                  Wrap(
                    spacing: 20,
                    runSpacing: 16,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      SegmentedButton<bool>(
                        segments: const [
                          ButtonSegment(
                            value: false,
                            icon: Icon(Icons.piano_outlined),
                            label: Text('Piano'),
                          ),
                          ButtonSegment(
                            value: true,
                            icon: Icon(Icons.music_note_outlined),
                            label: Text('Guitarra'),
                          ),
                        ],
                        selected: {guitar},
                        onSelectionChanged: (value) =>
                            setState(() => guitar = value.single),
                      ),
                      Text(
                        guitar
                            ? '6 cuerdas · Afinación estándar'
                            : '2 octavas · Do4 — Si5',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  LayoutBuilder(
                    builder: (context, size) {
                      final instrument = instrumentPanel(current);
                      final result = resultPanel(current, matches);
                      return size.maxWidth >= 950
                          ? Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(flex: 7, child: instrument),
                                const SizedBox(width: 20),
                                Expanded(flex: 3, child: result),
                              ],
                            )
                          : Column(
                              children: [
                                instrument,
                                const SizedBox(height: 20),
                                result,
                              ],
                            );
                    },
                  ),
                  const SizedBox(height: 20),
                  Card.filled(
                    margin: EdgeInsets.zero,
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.lightbulb_outline_rounded,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Cada nota cuenta',
                                  style: theme.textTheme.titleMedium,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  guitar
                                      ? 'Selecciona un traste por cuerda. El 0 es la cuerda al aire; × la silencia. Pulsa una posición de nuevo para quitarla.'
                                      : 'Pulsa para seleccionar; vuelve a pulsar para quitar. Cambia la nota más grave y explora cómo un mismo acorde puede tener distintas inversiones.',
                                  style: theme.textTheme.bodyMedium,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),
                  Text(
                    'Hecho para explorar. Diseñado para músicos.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget instrumentPanel(List<int> current) {
    final theme = Theme.of(context);
    return Card.outlined(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 24,
              runSpacing: 12,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  guitar ? 'Tu diapasón' : 'Tu teclado',
                  style: theme.textTheme.titleLarge,
                ),
                FilledButton.tonalIcon(
                  onPressed: current.isEmpty ? null : clear,
                  icon: const Icon(Icons.restart_alt),
                  label: const Text('Limpiar'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Haz espacio para una nueva combinación.',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            if (guitar)
              Guitar(
                frets: frets,
                onSelect: (string, fret) => setState(
                  () => frets[string] = frets[string] == fret ? null : fret,
                ),
              )
            else
              Piano(
                selected: piano,
                onSelect: (midi) => setState(() {
                  if (!piano.add(midi)) piano.remove(midi);
                }),
              ),
            const SizedBox(height: 20),
            Text(
              '${current.length} notas seleccionadas',
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 16),
            Text('Prueba una combinación', style: theme.textTheme.titleSmall),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var i = 0; i < 3; i++)
                  ActionChip(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                    labelStyle: GoogleFonts.roboto(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                    label: Text(['Do mayor', 'La menor 7', 'Do / Mi'][i]),
                    avatar: const Icon(Icons.north_east, size: 18),
                    onPressed: () => example(i),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget resultPanel(List<int> current, List<ChordMatch> matches) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final match = matches.firstOrNull;
    return SizedBox(
      width: double.infinity,
      child: Card.filled(
        margin: EdgeInsets.zero,
        color: colors.primaryContainer,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: DefaultTextStyle.merge(
            style: TextStyle(color: colors.onPrimaryContainer),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.auto_awesome, color: colors.onPrimaryContainer),
                    const SizedBox(width: 12),
                    Text(
                      'Tu acorde',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: colors.onPrimaryContainer,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Semantics(
                  liveRegion: true,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          match?.symbol ?? (current.isEmpty ? '—' : '…'),
                          style: theme.textTheme.displayLarge?.copyWith(
                            color: colors.onPrimaryContainer,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        match?.name ??
                            (current.isEmpty
                                ? 'Todo empieza con una nota'
                                : current.map((n) => n % 12).toSet().length < 2
                                ? 'Añade más notas'
                                : 'Sin coincidencia exacta'),
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: colors.onPrimaryContainer,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        match?.position ??
                            'Selecciona notas para explorar un acorde.',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                const Divider(),
                const SizedBox(height: 16),
                const Text('Notas que lo forman'),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final pitch in current.map((n) => n % 12).toSet())
                      Chip(label: Text(noteName(pitch))),
                  ],
                ),
                const SizedBox(height: 20),
                if (matches.length > 1) ...[
                  const Text('También puede ser'),
                  const SizedBox(height: 8),
                  for (final other in matches.skip(1))
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text('${other.symbol} · ${other.name}'),
                    ),
                ] else
                  Text(
                    match != null
                        ? 'Una combinación, muchas posibilidades.'
                        : 'Las combinaciones desconocidas no se fuerzan a un acorde.',
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
