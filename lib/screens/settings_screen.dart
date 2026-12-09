import 'package:flutter/material.dart';

import '../models.dart';
import '../store.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.store});

  final AppStore store;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final notes = store.notes.length;
    final pages = store.notes.fold(0, (a, n) => a + n.pages.length);
    final strokes = store.notes.fold(0, (a, n) => a + n.strokeCount);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
          children: [
            Text(
              'Ajustes',
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: -0.8,
              ),
            ),
            const SizedBox(height: 18),

            _Section(
              title: 'Apariencia',
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  child: SegmentedButton<ThemeMode>(
                    segments: const [
                      ButtonSegment(
                        value: ThemeMode.system,
                        label: Text('Sistema'),
                        icon: Icon(Icons.brightness_auto_rounded, size: 18),
                      ),
                      ButtonSegment(
                        value: ThemeMode.light,
                        label: Text('Claro'),
                        icon: Icon(Icons.light_mode_rounded, size: 18),
                      ),
                      ButtonSegment(
                        value: ThemeMode.dark,
                        label: Text('Oscuro'),
                        icon: Icon(Icons.dark_mode_rounded, size: 18),
                      ),
                    ],
                    selected: {store.themeMode},
                    onSelectionChanged: (s) => store.setThemeMode(s.first),
                  ),
                ),
                SwitchListTile(
                  value: store.gridView,
                  onChanged: store.setGridView,
                  title: const Text('Vista de cuadrícula'),
                  subtitle: const Text('Notas como tarjetas en lugar de lista'),
                ),
                ListTile(
                  title: const Text('Fondo de página por defecto'),
                  subtitle: Text(switch (store.defaultPaper) {
                    PaperStyle.blank => 'En blanco',
                    PaperStyle.ruled => 'Rayas',
                    PaperStyle.grid => 'Cuadrícula',
                    PaperStyle.dotted => 'Puntos',
                  }),
                  trailing: PopupMenuButton<PaperStyle>(
                    icon: const Icon(Icons.texture_rounded),
                    onSelected: store.setDefaultPaper,
                    itemBuilder: (_) => const [
                      PopupMenuItem(
                        value: PaperStyle.blank,
                        child: Text('En blanco'),
                      ),
                      PopupMenuItem(
                        value: PaperStyle.ruled,
                        child: Text('Rayas'),
                      ),
                      PopupMenuItem(
                        value: PaperStyle.grid,
                        child: Text('Cuadrícula'),
                      ),
                      PopupMenuItem(
                        value: PaperStyle.dotted,
                        child: Text('Puntos'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            _Section(
              title: 'Tinta',
              children: [
                SwitchListTile(
                  title: const Text('Escribir con el dedo'),
                  subtitle: const Text(
                    'Permite usar el dedo además del lápiz óptico.',
                  ),
                  value: !store.stylusOnly,
                  onChanged: (enabled) => store.setStylusOnly(!enabled),
                ),
                ListTile(
                  title: const Text('Color y grosor del lápiz'),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Row(
                      children: [
                        Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            color: store.penColorFor(theme.brightness),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text('${store.penWidth.toStringAsFixed(1)} px'),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: Wrap(
                    spacing: 10,
                    children: [
                      for (final c in const [
                        Color(0xFF1F1F29),
                        Color(0xFF2F6FED),
                        Color(0xFFD93A5B),
                        Color(0xFF2E9E7B),
                        Color(0xFFE0873A),
                        Color(0xFF8B5BD6),
                        Colors.white,
                      ])
                        GestureDetector(
                          onTap: () => store.setPen(
                            c,
                            store.penWidth,
                            brightness: theme.brightness,
                          ),
                          child: Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: c,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: c == store.penColorFor(theme.brightness)
                                    ? theme.colorScheme.primary
                                    : c == Colors.white
                                    ? theme.colorScheme.outline
                                    : Colors.transparent,
                                width: 3,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            _Section(
              title: 'Datos',
              children: [
                ListTile(
                  leading: const Icon(Icons.notes_rounded),
                  title: const Text('Notas'),
                  trailing: Text('$notes'),
                ),
                ListTile(
                  leading: const Icon(Icons.layers_outlined),
                  title: const Text('Páginas'),
                  trailing: Text('$pages'),
                ),
                ListTile(
                  leading: const Icon(Icons.gesture_rounded),
                  title: const Text('Trazos de tinta'),
                  trailing: Text('$strokes'),
                ),
                ListTile(
                  leading: const Icon(Icons.mic_none_rounded),
                  title: const Text('Grabaciones'),
                  trailing: Text('${store.recordings.length}'),
                ),
              ],
            ),
            const SizedBox(height: 16),

            _Section(
              title: 'Acerca de ZenGraph',
              children: [
                const ListTile(
                  leading: Icon(Icons.offline_bolt_outlined),
                  title: Text('100% local'),
                  subtitle: Text(
                    'Sin cuentas, sin red, sin IA. Tus notas nunca salen del dispositivo.',
                  ),
                ),
                const ListTile(
                  leading: Icon(Icons.draw_outlined),
                  title: Text('Tinta vectorial'),
                  subtitle: Text(
                    'Trazos con presión, borrador, deshacer y export a PNG.',
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.info_outline_rounded),
                  title: const Text('Versión'),
                  trailing: Text(
                    '1.11.0',
                    style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Center(
              child: Text(
                'ZenGraph · caligrafía y sonidos para escribir a tu ritmo',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.outline,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 6, bottom: 8),
          child: Text(
            title.toUpperCase(),
            style: theme.textTheme.labelSmall?.copyWith(
              letterSpacing: 1.1,
              fontWeight: FontWeight.w700,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        Card(child: Column(children: children)),
      ],
    );
  }
}
