import 'package:flutter/material.dart';

import '../models.dart';
import '../store.dart';
import 'editor_screen.dart';

class NoteTemplate {
  const NoteTemplate({
    required this.name,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.title,
    this.paper = PaperStyle.ruled,
  });

  final String name;
  final String subtitle;
  final IconData icon;
  final Color color;
  final String title;
  final PaperStyle paper;
}

const kTemplates = <NoteTemplate>[
  NoteTemplate(
    name: 'Reunión',
    subtitle: 'Rayas para el acta',
    icon: Icons.groups_2_outlined,
    color: Color(0xFF5B5BD6),
    title: 'Reunión',
  ),
  NoteTemplate(
    name: 'Clase',
    subtitle: 'Cuadrícula para apuntes',
    icon: Icons.school_outlined,
    color: Color(0xFF2E9E7B),
    title: 'Clase',
  ),
  NoteTemplate(
    name: 'Diario',
    subtitle: 'Página rayada por día',
    icon: Icons.wb_twilight_outlined,
    color: Color(0xFFE0873A),
    title: 'Diario',
  ),
  NoteTemplate(
    name: 'Ideas',
    subtitle: 'Puntos para bocetar',
    icon: Icons.lightbulb_outline_rounded,
    color: Color(0xFFC94F6D),
    title: 'Ideas',
  ),
  NoteTemplate(
    name: 'Lista',
    subtitle: 'Rayas para tu lista',
    icon: Icons.checklist_rounded,
    color: Color(0xFF3B82B5),
    title: 'Lista de tareas',
  ),
  NoteTemplate(
    name: 'Cuadrícula',
    subtitle: 'Cuadrícula libre',
    icon: Icons.grid_on_rounded,
    color: Color(0xFF8B5BD6),
    title: 'Boceto',
    paper: PaperStyle.grid,
  ),
];

class TemplatesScreen extends StatelessWidget {
  const TemplatesScreen({
    super.key,
    required this.store,
    this.selectMode = false,
  });

  final AppStore store;
  final bool selectMode;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final content = CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Plantillas',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.8,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Empieza con una estructura lista para escribir.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 240,
              mainAxisSpacing: 14,
              crossAxisSpacing: 14,
              childAspectRatio: 1.05,
            ),
            delegate: SliverChildBuilderDelegate(
              (context, i) => _TemplateCard(
                template: kTemplates[i],
                onTap: () => _use(context, kTemplates[i]),
              ),
              childCount: kTemplates.length,
            ),
          ),
        ),
      ],
    );

    if (selectMode) {
      return Scaffold(
        appBar: AppBar(title: const Text('Elegir plantilla')),
        body: content,
      );
    }
    return Scaffold(body: SafeArea(child: content));
  }

  void _use(BuildContext context, NoteTemplate template) {
    final note = store.createNote(title: template.title, paper: template.paper);
    final navigator = Navigator.of(context);
    if (selectMode) {
      navigator.pop();
    }
    navigator.push(
      MaterialPageRoute(
        builder: (_) => EditorScreen(store: store, note: note),
      ),
    );
  }
}

class _TemplateCard extends StatelessWidget {
  const _TemplateCard({required this.template, required this.onTap});

  final NoteTemplate template;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: template.color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(template.icon, color: template.color, size: 22),
              ),
              const Spacer(),
              Text(
                template.name,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                template.subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
