# Acorde

Prototipo Flutter para identificar acordes desde un piano y un diapasón interactivos. Interfaz en español con Material Design 3, sin servicios externos ni dependencias musicales.

La interfaz utiliza `AppBar`, `SegmentedButton`, tarjetas Material, `FilledButton.tonalIcon` y chips. Los colores se generan con `ColorScheme.fromSeed` y la tipografía usa el `TextTheme` de Material.

## Ejecutar

Requiere Flutter estable con Dart 3.12.2 o superior.

```sh
flutter pub get
flutter run -d chrome
```

También se puede servir sin Chrome instalado:

```sh
flutter run -d web-server --web-hostname 0.0.0.0 --web-port 8080
```

Abre http://localhost:8080. Para generar los archivos estáticos: `flutter build web`; el resultado está en `build/web`.

Verificación: `flutter analyze` y `flutter test`.

## Demo

La aplicación empieza con Do mayor. Pulsa teclas para activar/desactivar notas; no hace falta mantenerlas presionadas. Prueba los ejemplos de Do mayor, La menor séptima y Do/Mi. En guitarra, pulsa un traste (0 = cuerda al aire) o × para silenciarla. Cada instrumento conserva su propia selección. Los controles admiten clic, toque y navegación mediante Tab/Enter; el diapasón y el teclado se desplazan horizontalmente en pantallas pequeñas.

## Organización

- `lib/music.dart`: notas MIDI, afinación y detector puro, independiente de Flutter.
- `lib/widgets/instruments.dart`: teclado y diapasón con estados seleccionados y etiquetas accesibles.
- `lib/main.dart`: estado de la demo, controles y presentación de resultados.
- `test/music_test.dart`: transposiciones de todas las plantillas, inversiones, duplicados, ambigüedad, guitarra y flujo de interfaz.

## Detección

Se convierte cada nota MIDI a una clase de altura (`nota % 12`), eliminando duplicados de octava. Cada nota seleccionada se prueba como fundamental: sus intervalos relativos se comparan exactamente con un catálogo de tríadas, suspendidos, séptimas, sextas, acordes añadidos, novenas y quintas. La nota MIDI más grave determina el bajo; si difiere de la fundamental se muestra una inversión con notación de barra (`C/E`).

Varias interpretaciones pueden ser correctas (por ejemplo Am7 y C6/A). Se prioriza la fundamental en el bajo, luego un orden estable de plantillas, y se muestran las alternativas. Sin contexto armónico no existe una respuesta única. Las combinaciones fuera del catálogo se indican como «Sin coincidencia exacta»; no se ignoran notas para forzar un resultado. No se infieren fundamentales ausentes ni voicings incompletos.

## Decisiones y alcance

- **Flutter**: disponible en este entorno; ofrece una implementación compartida y widgets accesibles para web y móvil. Se entrega el destino web listo para una demo sin instalación. Para empaquetar móvil hay que generar el destino con `flutter create --platforms android,ios .` y disponer del SDK correspondiente.
- Piano de dos octavas, Do4–Si5. Guitarra de seis cuerdas, afinación estándar Mi2–La2–Re3–Sol3–Si3–Mi4 y trastes 0–12. La cuerda aguda aparece arriba y solo puede haber una posición activa por cuerda.
- Notación española y símbolos internacionales. Se usan nombres enarmónicos fijos (Do♯, Mi♭, etc.); no se deduce la ortografía tonal.
- Audio sería viable con un sintetizador, pero no es necesario para reconocer selecciones. Audio, micrófono y grabación quedan fuera del prototipo para mantener el alcance centrado en la interacción y la detección. No se solicitan permisos.
- Estado local durante la sesión; sin cuentas ni persistencia de las selecciones.
