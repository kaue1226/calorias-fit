import 'package:flutter/material.dart';

import 'data/app_database.dart';
import 'data/local_repository.dart';
import 'features/log_screens.dart';
import 'features/profile_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Abre/cria o banco local na primeira execução e valida sua inicialização.
  await AppDatabase.instance.database;
  await LocalRepository.instance.seedFoodCatalog();
  final storedTheme = await LocalRepository.instance.setting('themeMode');
  final theme = ThemeMode.values.where((item) => item.name == storedTheme).firstOrNull ?? ThemeMode.system;
  runApp(CaloriasFitApp(initialThemeMode: theme));
}

class CaloriasFitApp extends StatefulWidget {
  const CaloriasFitApp({required this.initialThemeMode, super.key});
  final ThemeMode initialThemeMode;

  @override
  State<CaloriasFitApp> createState() => _CaloriasFitAppState();
}

class _CaloriasFitAppState extends State<CaloriasFitApp> {
  late ThemeMode _themeMode = widget.initialThemeMode;

  Future<void> _setThemeMode(ThemeMode value) async {
    setState(() => _themeMode = value);
    await LocalRepository.instance.setSetting('themeMode', value.name);
  }

  @override
  Widget build(BuildContext context) {
    const seed = Color(0xFF2F8F62);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'caloriasFit',
      themeMode: _themeMode,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: seed),
        scaffoldBackgroundColor: const Color(0xFFF7F8F6),
        cardTheme: const CardThemeData(elevation: 0, margin: EdgeInsets.zero),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF69C995),
          brightness: Brightness.dark,
        ),
        cardTheme: const CardThemeData(elevation: 0, margin: EdgeInsets.zero),
      ),
      home: HomeShell(
        themeMode: _themeMode,
        onThemeChanged: _setThemeMode,
      ),
    );
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({
    required this.themeMode,
    required this.onThemeChanged,
    super.key,
  });

  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeChanged;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final screens = [
      DashboardScreen(onOpenTab: _selectTab),
      const ExerciseListScreen(),
      const MealListScreen(),
      const ProfileScreen(),
    ];
    return Scaffold(
      body: SafeArea(child: IndexedStack(index: _selectedIndex, children: screens)),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _selectTab,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.grid_view_outlined),
            selectedIcon: Icon(Icons.grid_view_rounded),
            label: 'Início',
          ),
          NavigationDestination(
            icon: Icon(Icons.fitness_center_outlined),
            selectedIcon: Icon(Icons.fitness_center),
            label: 'Exercícios',
          ),
          NavigationDestination(
            icon: Icon(Icons.restaurant_outlined),
            selectedIcon: Icon(Icons.restaurant),
            label: 'Alimentação',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Perfil',
          ),
        ],
      ),
    );
  }

  void _selectTab(int index) => setState(() => _selectedIndex = index);
}

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({required this.onOpenTab, super.key});

  final ValueChanged<int> onOpenTab;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final today = DateTime.now();
    final date = '${today.day}/${today.month}/${today.year}';
    return CustomScrollView(
      slivers: [
        SliverAppBar(
          floating: true,
          title: const Text('caloriasFit', style: TextStyle(fontWeight: FontWeight.w800)),
          actions: [
            IconButton(
              tooltip: 'Tema',
              onPressed: () => _showThemePicker(context),
              icon: const Icon(Icons.palette_outlined),
            ),
          ],
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          sliver: SliverList.list(children: [
            Text(date, style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 6),
            Text('Seu dia, no seu ritmo.', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            FutureBuilder<Map<String, int>>(
              future: LocalRepository.instance.streakStatus(today),
              builder: (context, snapshot) {
                final status = snapshot.data ?? const {'target': 3, 'activeDays': 0, 'streakWeeks': 0};
                final target = status['target']!;
                final active = status['activeDays']!;
                final progress = (active / target).clamp(0.0, 1.0);
                return Card(color: colors.primaryContainer, child: Padding(padding: const EdgeInsets.all(18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [AnimatedContainer(duration: const Duration(milliseconds: 350), padding: const EdgeInsets.all(5), decoration: BoxDecoration(shape: BoxShape.circle, boxShadow: (status['streakWeeks']! > 0 || active > 0) ? [BoxShadow(color: Colors.deepOrange.withValues(alpha: 0.42), blurRadius: 16, spreadRadius: 2)] : const []), child: Icon(Icons.local_fire_department_rounded, color: (status['streakWeeks']! > 0 || active > 0) ? Colors.deepOrangeAccent : colors.onPrimaryContainer.withValues(alpha: 0.55), size: 32)), const SizedBox(width: 12), Expanded(child: Text('${status['streakWeeks']} ${status['streakWeeks'] == 1 ? 'semana' : 'semanas'} de ofensiva', style: Theme.of(context).textTheme.titleLarge?.copyWith(color: colors.onPrimaryContainer, fontWeight: FontWeight.bold)))]),
                  const SizedBox(height: 12), Text('$active de $target dias ativos nesta semana', style: TextStyle(color: colors.onPrimaryContainer)),
                  const SizedBox(height: 8), LinearProgressIndicator(value: progress, minHeight: 9, borderRadius: BorderRadius.circular(12)),
                  const SizedBox(height: 8), Text(active >= target ? 'Meta da semana concluída. Muito bem!' : 'Cada dia ativo aproxima você da meta. Dias de descanso estão no plano.', style: TextStyle(color: colors.onPrimaryContainer)),
                ])));
              },
            ),
            const SizedBox(height: 14),
            FutureBuilder<Map<String, double>>(
              future: LocalRepository.instance.totals(today),
              builder: (context, snapshot) {
                final totals = snapshot.data ?? const {'food': 0.0, 'exercise': 0.0};
                return Row(children: [
                  Expanded(child: _SummaryCard(title: 'Consumidas', value: '${totals['food']!.round()}', unit: 'kcal', icon: Icons.restaurant, color: colors.tertiaryContainer)),
                  const SizedBox(width: 12),
                  Expanded(child: _SummaryCard(title: 'Exercícios', value: '${totals['exercise']!.round()}', unit: 'kcal', icon: Icons.directions_run, color: colors.secondaryContainer)),
                ]);
              },
            ),
            const SizedBox(height: 10),
            FutureBuilder<Map<String, double>>(
              future: LocalRepository.instance.totals(today),
              builder: (context, snapshot) {
                final totals = snapshot.data ?? const {'food': 0.0, 'exercise': 0.0};
                final balance = totals['food']! - totals['exercise']!;
                return _SummaryCard(title: 'Saldo do dia', value: '${balance.round()}', unit: 'kcal', icon: Icons.balance_outlined, color: colors.primaryContainer);
              },
            ),
            const SizedBox(height: 20),
            Text('Comece por aqui', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            _ActionTile(icon: Icons.add_circle_outline, title: 'Adicionar exercício', subtitle: 'Registre cardio ou treino', onTap: () => onOpenTab(1)),
            const SizedBox(height: 10),
            _ActionTile(icon: Icons.add_circle_outline, title: 'Registrar refeição', subtitle: 'Adicione alimentos e quantidades', onTap: () => onOpenTab(2)),
          ]),
        ),
      ],
    );
  }

  void _showThemePicker(BuildContext context) {
    final shell = context.findAncestorStateOfType<_HomeShellState>();
    if (shell == null) return;
    showModalBottomSheet<void>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const ListTile(title: Text('Aparência', style: TextStyle(fontWeight: FontWeight.bold))),
          _themeOption(context, shell, ThemeMode.system, 'Seguir o sistema', Icons.settings_suggest_outlined),
          _themeOption(context, shell, ThemeMode.light, 'Tema claro', Icons.light_mode_outlined),
          _themeOption(context, shell, ThemeMode.dark, 'Tema escuro', Icons.dark_mode_outlined),
        ]),
      ),
    );
  }

  Widget _themeOption(BuildContext context, _HomeShellState shell, ThemeMode mode, String label, IconData icon) {
    return ListTile(
      leading: Icon(icon),
      title: Text(label),
      trailing: shell.widget.themeMode == mode ? const Icon(Icons.check) : null,
      onTap: () {
        shell.widget.onThemeChanged(mode);
        Navigator.pop(context);
      },
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.title, required this.value, required this.unit, required this.icon, required this.color});

  final String title;
  final String value;
  final String unit;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => Card(
        color: color,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(icon),
            const SizedBox(height: 10),
            Text(title, style: Theme.of(context).textTheme.bodyMedium),
            Text('$value $unit', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
          ]),
        ),
      );
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({required this.icon, required this.title, required this.subtitle, required this.onTap});

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
        child: ListTile(
          leading: CircleAvatar(child: Icon(icon)),
          title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
          subtitle: Text(subtitle),
          trailing: const Icon(Icons.chevron_right),
          onTap: onTap,
        ),
      );
}

class ExercisesScreen extends StatelessWidget {
  const ExercisesScreen({super.key});

  @override
  Widget build(BuildContext context) => _FeaturePlaceholder(
        title: 'Exercícios',
        subtitle: 'Registre cardio e treinos. Suas estimativas e ajustes ficarão salvos neste aparelho.',
        icon: Icons.fitness_center_outlined,
        actionLabel: 'Adicionar exercício',
        onAdd: () => _showComingSoon(context),
      );
}

class MealsScreen extends StatelessWidget {
  const MealsScreen({super.key});

  @override
  Widget build(BuildContext context) => _FeaturePlaceholder(
        title: 'Alimentação',
        subtitle: 'Busque no catálogo local ou cadastre alimentos. Seus registros ficam salvos offline no aparelho.',
        icon: Icons.restaurant_outlined,
        actionLabel: 'Adicionar refeição',
        onAdd: () => _showComingSoon(context),
      );
}

class _FeaturePlaceholder extends StatelessWidget {
  const _FeaturePlaceholder({required this.title, required this.subtitle, required this.icon, required this.actionLabel, required this.onAdd});

  final String title;
  final String subtitle;
  final IconData icon;
  final String actionLabel;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(title)),
        body: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const SizedBox(height: 20),
            Icon(icon, size: 42, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 14),
            Text('Seu progresso começa com um registro.', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(subtitle),
            const SizedBox(height: 20),
            FilledButton.icon(onPressed: onAdd, icon: const Icon(Icons.add), label: Text(actionLabel)),
          ]),
        ),
      );
}

void _showComingSoon(BuildContext context) {
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text('Formulário será implementado na próxima etapa.')),
  );
}
