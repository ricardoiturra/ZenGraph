import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

import 'music/global.dart';
import 'screens/audio_screen.dart';
import 'screens/editor_screen.dart';
import 'widgets/ink_canvas.dart';
import 'screens/folders_screen.dart';
import 'screens/home_screen.dart';
import 'screens/practice_screen.dart';
import 'screens/practice_sound.dart';
import 'screens/settings_screen.dart';
import 'store.dart';
import 'widgets/mini_player.dart';
import 'theme.dart';

/// Optional deep-link parameters (web only), used by the screenshot harness:
/// `?seed=1&tab=0&open=0&tool=pen&paper=grid`.
class LaunchParams {
  const LaunchParams({
    this.seed = false,
    this.tab = 0,
    this.open,
    this.tool,
    this.paper,
  });

  final bool seed;
  final int tab;
  final int? open;
  final String? tool;
  final String? paper;

  factory LaunchParams.fromUri(Uri uri) {
    if (!kIsWeb) return const LaunchParams();
    final q = uri.queryParameters;
    return LaunchParams(
      seed: q['seed'] == '1',
      tab: int.tryParse(q['tab'] ?? '') ?? 0,
      open: int.tryParse(q['open'] ?? ''),
      tool: q['tool'],
      paper: q['paper'],
    );
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = AppStore();
  await store.load();
  final params = LaunchParams.fromUri(Uri.base);
  music.setVolume(store.musicVolume);
  String? currentTrack;
  music.addListener(() {
    final track = music.track?.id;
    if (track == currentTrack) return;
    currentTrack = track;
    store.rememberPracticeSound(track);
  });
  if (params.seed) store.seedDemo();
  runApp(ZenGraphApp(store: store, params: params));
}

class ZenGraphApp extends StatefulWidget {
  const ZenGraphApp({
    super.key,
    required this.store,
    this.params = const LaunchParams(),
  });

  final AppStore store;
  final LaunchParams params;

  @override
  State<ZenGraphApp> createState() => _ZenGraphAppState();
}

class _ZenGraphAppState extends State<ZenGraphApp> {
  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.store,
      builder: (context, _) => MaterialApp(
        title: 'ZenGraph',
        debugShowCheckedModeBanner: false,
        theme: ZenGraphTheme.light(),
        darkTheme: ZenGraphTheme.dark(),
        themeMode: widget.store.themeMode,
        home: RootShell(store: widget.store, params: widget.params),
      ),
    );
  }
}

class RootShell extends StatefulWidget {
  const RootShell({
    super.key,
    required this.store,
    this.params = const LaunchParams(),
  });

  final AppStore store;
  final LaunchParams params;

  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> {
  late int _index = widget.params.seed
      ? (widget.params.tab == 4 ? 2 : 1)
      : widget.params.tab.clamp(0, 2);

  @override
  void initState() {
    super.initState();
    final open = widget.params.open;
    if (open != null && open >= 0 && open < widget.store.notes.length) {
      final note = widget.store.notes[open];
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => EditorScreen(
              store: widget.store,
              note: note,
              initialTool: switch (widget.params.tool) {
                'eraser' => InkTool.eraser,
                'text' => InkTool.text,
                'hand' => InkTool.hand,
                _ => InkTool.pen,
              },
            ),
          ),
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final pages = [
          PracticeScreen(store: store),
          HomeScreen(
            store: store,
            onOpenFolders: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => FoldersScreen(store: store)),
            ),
            onOpenAudio: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => AudioScreen(store: store)),
            ),
          ),
          SettingsScreen(store: store),
        ];
        return Scaffold(
          body: IndexedStack(index: _index, children: pages),
          bottomNavigationBar: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              MiniPlayer(
                compact: true,
                onOpen: () => openPracticeSound(context, store),
              ),
              NavigationBar(
                selectedIndex: _index,
                onDestinationSelected: (i) => setState(() => _index = i),
                destinations: const [
                  NavigationDestination(
                    icon: Icon(Icons.gesture),
                    selectedIcon: Icon(Icons.gesture),
                    label: 'Practicar',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.menu_book_outlined),
                    selectedIcon: Icon(Icons.menu_book),
                    label: 'Cuadernos',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.tune_outlined),
                    selectedIcon: Icon(Icons.tune_rounded),
                    label: 'Ajustes',
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
