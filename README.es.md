# ZenGraph

**ZenGraph — cuaderno local de caligrafía y sonido para relajarse, para Android y web. Hecha con Flutter.**

> Antes *Kaligraph*. El paquete Dart ahora es `zengraph`; el `applicationId` de Android sigue
> siendo `com.riturra.kaligraph` para que las instalaciones existentes conserven sus notas al
> actualizar.

[![Licencia: MIT](https://img.shields.io/badge/licencia-MIT-blue.svg)](LICENSE)

ZenGraph es un cuaderno de tinta por páginas: cada nota es una pila de hojas tipo papel donde
dibujas con el lápiz. Los trazos se guardan como vectores con presión, así que se mantienen nítidos
al hacer zoom y al exportar. Las guías de práctica se guardan junto con la tinta.
Nada sale del dispositivo: sin cuentas, sin sincronización, sin analítica y **sin permiso de red**.

> English: [README.md](README.md)

## Práctica de caligrafía

Abre **Practicar**, elige un sonido de fondo o silencio y empieza con trazos, letras o
tu propio texto. Pega el contenido o importa un archivo `.txt` UTF-8 de hasta 30.000
caracteres. La cursiva continua aparece en renglones pautados con espacio para
copiar debajo. Puedes ajustar el tamaño, cambiar el modelo a puntos y añadir una
cuadrícula. Para trazos y letras, crea una hoja completa en recuadros o renglones
con 2–16 filas y 1–8 columnas. La primera columna es **Modelo**, la segunda
**Repaso** y desde la tercera **Repaso punteado**. En **Trazos**, puedes omitir
Repaso y el punteado empieza en la segunda columna. En **Mi texto** puedes elegir
cualquiera de esos modos para el texto completo. Escribe sobre el modelo con el lápiz y ajusta la
visibilidad de la guía desde el menú del editor. La tinta y la página activa se guardan
en el cuaderno. Desde el mismo menú puedes exportar un PDF A4 con la guía o tu escritura.

En **Mi texto**, puedes combinar Modelo, Repaso, Repaso punteado y Líneas vacías.
Al menos una de las guías debe quedar activa. **Modo Zen** centra una palabra por
vez y usa la primera guía marcada. Ajusta el tamaño antes de abrir la hoja o
durante la práctica y navega con los botones de palabra anterior y siguiente.
La tinta cambia de grosor según la presión que reporta el lápiz.

El **modo oscuro** también se aplica a la hoja de práctica y a la vista previa de
Modo Zen. La paleta de tinta incluye blanco y conserva el color elegido. Al exportar
PNG o PDF, elige tinta, guías y fondo claro, oscuro o sin fondo.

El lápiz predeterminado es blanco en modo oscuro. Al exportar al tema de papel
opuesto, blanco y negro se intercambian. La barra flotante ofrece botones directos para lápiz y goma. Al plegarla,
un solo botón alterna entre ambos.

Consulta la [guía completa de ZenGraph](docs/GUIA.md) para aprender a escribir con
el dedo, usar ambos temas, configurar ejercicios y exportar.

## Capturas

| Claro | Oscuro |
|:--:|:--:|
| ![Inicio en claro](docs/shots/public-inicio-claro.png) | ![Inicio en oscuro](docs/shots/public-inicio-oscuro.png) |

| Selector de trazos | Modo Zen | Guías de texto |
|:--:|:--:|:--:|
| ![Selector de trazos](docs/shots/practicar-selector-trazos.png) | ![Modo Zen](docs/shots/modo-zen.png) | ![Guías de texto](docs/shots/texto-guias-superpuestas.png) |

## Funciones

| Área | Qué hace |
|---|---|
| Lienzo infinito | Cada página es una superficie sin bordes: pinza de dos dedos, mano para desplazar y cuadrícula dibujada por viewport |
| Renombrar y organizar | Renombra notas, archívalas en carpetas usadas como materias y ponles categorías |
| Categorías | Varias por nota, editables en un diálogo de chips y filtrables desde el inicio |
| Notas multipágina | Páginas ilimitadas, navegación y borrado |
| Tinta vectorial | Trazos con presión, suavizado Bézier, 7 colores, grosores seleccionables |
| Entrada | Solo lápiz por defecto; activa Escribir con el dedo si lo prefieres |
| Borrador | Borra trazos completos con indicador de radio |
| Deshacer / rehacer | Historial de 60 estados por nota |
| Fondos | Blanco, rayas (alineadas al texto), cuadrícula, puntos |
| Zoom y desplazamiento | Pinza con cualquier herramienta (0,2×–5×), mano para desplazar y «Centrar lienzo» sobre la tinta |
| Interfaz mínima | Una sola píldora flotante con herramienta, siete colores y menú; se colapsa a un asa de 40 px y se aparta mientras dibujas |
| Pantalla completa | Oculta la barra de la app y las barras del sistema (y pide pantalla completa al navegador en web); quedan el lienzo, la píldora colapsada y un botón de salida. Esc también sale |
| Carpetas | Crear, renombrar, eliminar y mover notas; el nombre aparece en la tarjeta |
| Favoritas y búsqueda | Busca en títulos y texto, filtra por estrella |
| Diseños | Cuadrícula de tarjetas o lista compacta |
| Plantillas | Reunión, clase, diario, ideas, lista, boceto |
| Audio | Grabación local, lista, reproducción, renombrar, borrar |
| Música de fondo | Ocho pistas sintetizadas, con reproductor que sigue sonando mientras escribes; los controles viven en la píldora y el volumen se recuerda |
| Playlists | Crear, renombrar, eliminar, reordenar, añadir pistas y reproducir la lista |
| Borrados seguros | Toda eliminación (nota, página, carpeta, playlist, pista, grabación) pide confirmación |
| Exportar | Página a PNG (documentos en Android, descarga en web) |
| Ajustes | Tema claro/oscuro/sistema, papel y lápiz por defecto, estadísticas |

Fuera de alcance por decisión de producto: edición de notas con teclado,
IA, reconocimiento de escritura y formas, cuentas, sincronización, telemetría y publicidad.

## Descarga para Android

[Descarga el APK en GitHub Releases](https://github.com/ricardoiturra/ZenGraph/releases/latest).
La descarga usa la firma de desarrollo para instalación manual. Para contribuir con Codex,
consulta la [habilidad ZenGraph](.agents/skills/zengraph/SKILL.md).

## Requisitos

- Flutter **3.50.2** (stable) con Dart 3.14.2+
- Android: `minSdk 24`, `targetSdk 36`, JDK 21 para Gradle
- Web: cualquier navegador moderno

## Empezar

```bash
git clone https://github.com/ricardoiturra/ZenGraph.git
cd ZenGraph
flutter pub get
flutter run -d chrome          # o un dispositivo Android conectado
```

Compilar artefactos:

```bash
flutter build apk --release    # build/app/outputs/flutter-apk/app-release.apk
flutter build web --release --no-web-resources-cdn    # build/web
```

Comprobaciones que corre la CI:

```bash
dart format --output=none --set-exit-if-changed lib test
flutter analyze --no-fatal-infos
flutter test
```

### Instalar por adb

```bash
adb install -r build/app/outputs/flutter-apk/app-release.apk
adb shell am start -n com.riturra.kaligraph/.MainActivity
```

## Arquitectura

```
lib/
  main.dart                  arranque, tema, shell de navegación inferior
  models.dart                Note, NotePage, Stroke, StrokePoint, NoteFolder, Recording
  store.dart                 estado (ChangeNotifier) + persistencia JSON
  theme.dart                 Material 3 y paleta de papel
  widgets/ink_canvas.dart    captura de punteros, pintores de tinta, papel y miniaturas
  screens/                   home, editor, carpetas, plantillas, audio, música, ajustes
  music/                     catálogo, servicio de reproducción y singleton
  widgets/mini_player.dart   barra compacta de «sonando ahora»
  widgets/note_dialogs.dart  diálogos de renombrar, categorías y carpeta
  widgets/editor_toolbar.dart píldora flotante: herramientas, colores, menú y colapso
  util/export_file.dart      export PNG por plataforma (dart:io / package:web)
tool/generate_audio.dart     generador DSP de assets/audio/*.wav
```

Decisiones clave:

- **Tinta vectorial de verdad**: cada trazo guarda muestras `(x, y, presión)`; se rasteriza sólo
  al pintar, así el zoom, las miniaturas y el PNG comparten los mismos datos.
- **Sin plugin de dibujo**: `CustomPainter` + `Listener`. `record` es el único plugin que toca
  hardware, y sólo el micrófono.
- **El tacto no dibuja**: la capa de tinta ignora todo evento `PointerDeviceKind.touch`, así que una
  palma apoyada no deja marcas. El multi-tacto cancela el trazo en curso y se entrega a
  `InteractiveViewer` para la pinza.
- **Persistencia JSON** en `shared_preferences`: suficiente para notas locales y fácil de migrar.
- **Offline por construcción**: el manifiesto elimina `INTERNET` y `ACCESS_NETWORK_STATE` con
  `tools:node="remove"`.

### Organizar notas

- **Renombrar**: mantén pulsada una tarjeta o toca el título dentro del editor.
- **Carpetas como materias**: la pestaña Carpetas crea temas («Cálculo», «Historia»…); una nota se
  mueve desde el menú de la tarjeta o del editor, y el nombre de la carpeta aparece en la tarjeta.
- **Categorías**: etiquetas libres como «Examen», «Teoría», «Práctica». Una nota puede tener varias,
  el inicio muestra un chip de filtro por categoría en uso y las tarjetas las listan.
- **Eliminar siempre confirma**: el diálogo dice qué desaparece (y qué no: las notas sobreviven al
  borrar una carpeta) y el botón de confirmar usa el color de error.
- **La música te acompaña**: el reproductor vive en la píldora del editor junto a los colores
  (tocar para pausar, mantener pulsado para saltar, menú para la biblioteca) y sigue accesible con
  la píldora colapsada. El volumen se guarda y se restaura al abrir la app.

### Biblioteca de sonidos generada

`assets/audio/*.wav` se produce con `dart run tool/generate_audio.dart`: bucles de 8 s a
22,05 kHz, 16 bits, escritos con un codificador WAV propio (sin samples de terceros, sin
licencias, sin red). Los tonos usan un número entero de ciclos y los ruidos son continuos, así
que `LoopMode.one` no hace clic al repetir.

| Pista | Qué es |
|---|---|
| Ruido blanco / rosa / marrón | Espectro plano, −3 dB/octava y ruido integrado |
| Lluvia suave | Base rosa + vaivén lento + gotas envolventes |
| Tono 432 Hz, Tono 528 Hz | Senos puros, marcados como experimentales |
| Pulso 40 Hz | Portadora de 400 Hz modulada en amplitud a 40 Hz |
| Binaural 200/210 Hz | Una portadora por oído, batido de 10 Hz, requiere auriculares |

Las pistas tonales son **experimentos de audio, no tratamientos**: la interfaz indica que no
tienen evidencia científica y no son afirmaciones médicas.

### Modo demo para capturas

Parámetros de URL (sólo web) que siembran datos de ejemplo:

```
/?seed=1                      # cuatro notas y dos carpetas
/?seed=1&open=1               # abre la nota 2 en el editor
/?seed=1&tab=3                # 0 notas · 1 carpetas · 2 plantillas · 3 música · 4 ajustes
/?seed=1&open=0&tool=eraser   # herramienta inicial: pen | eraser | text | hand
```

## Roadmap

- [ ] Icono y splash propios
- [ ] Sesión multimedia / controles en pantalla de bloqueo
- [ ] Insertar imágenes en la página
- [ ] Lazo de selección (mover / copiar trazos)
- [ ] Exportar cuadernos libres a PDF multipágina
- [ ] Infraestructura de traducciones (hoy la UI está en español)
- [ ] Tests de widget y golden para el editor

## Contribuir

Los issues y pull requests son bienvenidos. Lee [CONTRIBUTING.md](CONTRIBUTING.md) y el
[Code of Conduct](CODE_OF_CONDUCT.md). Los reportes de seguridad siguen [SECURITY.md](SECURITY.md).

## Licencia

[MIT](LICENSE) © 2026 Ricardo Iturra.

ZenGraph es una implementación independiente inspirada en las funciones de una app comercial de
notas (`com.tcl.ai.note.hd`). No contiene código, recursos, fuentes, modelos ni marcas de esa
aplicación.
