import 'package:flutter/material.dart';

import '../data/local_repository.dart';
import '../data/food_catalog.dart';

class ExerciseListScreen extends StatefulWidget {
  const ExerciseListScreen({super.key});
  @override
  State<ExerciseListScreen> createState() => _ExerciseListScreenState();
}

class _ExerciseListScreenState extends State<ExerciseListScreen> {
  Future<List<Map<String, Object?>>> _load() => LocalRepository.instance.exercises(DateTime.now());

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Exercícios')),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _add,
          icon: const Icon(Icons.add),
          label: const Text('Adicionar'),
        ),
        body: FutureBuilder(
          future: _load(),
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) return const Center(child: CircularProgressIndicator());
            if (snapshot.hasError) return Center(child: Text('Não foi possível carregar: ${snapshot.error}'));
            final rows = snapshot.data ?? [];
            if (rows.isEmpty) return const _EmptyState(icon: Icons.fitness_center, title: 'Seu primeiro treino começa aqui', text: 'Registre cardio ou treino. Seus dados ficam neste aparelho.');
            return ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
              itemCount: rows.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final row = rows[index];
                return Card(child: ListTile(
                  leading: CircleAvatar(child: Icon(row['category'] == 'cardio' ? Icons.directions_run : Icons.fitness_center)),
                  title: Text('${row['activity_type']} · ${row['time_of_day']}'),
                  subtitle: Text('${row['duration_minutes']} min${row['distance_km'] == null ? '' : ' · ${row['distance_km']} km'}'),
                  trailing: Row(mainAxisSize: MainAxisSize.min, children: [Text('${(row['final_kcal'] as num).round()} kcal'), IconButton(icon: const Icon(Icons.edit_outlined), onPressed: () async { final saved = await showModalBottomSheet<bool>(context: context, isScrollControlled: true, useSafeArea: true, builder: (_) => _ExerciseForm(initial: row)); if (saved == true && mounted) setState(() {}); }), IconButton(icon: const Icon(Icons.delete_outline), onPressed: () async { await LocalRepository.instance.deleteExercise(row['id'] as int); setState(() {}); })]),
                ));
              },
            );
          },
        ),
      );

  Future<void> _add() async {
    final saved = await showModalBottomSheet<bool>(context: context, isScrollControlled: true, useSafeArea: true, builder: (_) => const _ExerciseForm());
    if (saved == true && mounted) setState(() {});
  }
}

class _ExerciseForm extends StatefulWidget {
  const _ExerciseForm({this.initial});
  final Map<String, Object?>? initial;
  @override
  State<_ExerciseForm> createState() => _ExerciseFormState();
}

class _ExerciseFormState extends State<_ExerciseForm> {
  final _form = GlobalKey<FormState>();
  final _minutes = TextEditingController();
  final _distance = TextEditingController();
  final _weight = TextEditingController();
  final _manual = TextEditingController();
  final _steps = TextEditingController();
  String _category = 'cardio';
  String _type = 'Corrida';
  bool _useManual = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final row = widget.initial;
    if (row == null) _loadProfileWeight();
    if (row != null) {
      _category = row['category'] as String;
      _type = row['activity_type'] as String;
      _minutes.text = '${row['duration_minutes']}';
      _distance.text = row['distance_km']?.toString() ?? '';
      _steps.text = row['steps_per_km']?.toString() ?? '';
      _manual.text = '${row['final_kcal']}';
      _useManual = row['calorie_source'] != 'estimate';
    }
  }

  Future<void> _loadProfileWeight() async {
    final profile = await LocalRepository.instance.bodyProfile();
    if (mounted && _weight.text.isEmpty && profile['weight_kg'] != null) {
      setState(() => _weight.text = '${profile['weight_kg']}');
    }
  }

  double _number(TextEditingController c) => double.tryParse(c.text.replaceAll(',', '.')) ?? 0;
  double get _estimate {
    final min = _number(_minutes);
    final weight = _number(_weight);
    final met = _category == 'cardio' ? (_type == 'Caminhada' ? 3.5 : _type == 'Bicicleta' ? 6.8 : 8.3) : 3.5;
    return weight > 0 ? met * 3.5 * weight / 200 * min : met * 1.2 * min;
  }

  @override
  void dispose() { _minutes.dispose(); _distance.dispose(); _weight.dispose(); _manual.dispose(); _steps.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.viewInsetsOf(context).bottom + 20),
        child: Form(key: _form, child: ListView(shrinkWrap: true, children: [
          Text('Adicionar exercício', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          SegmentedButton<String>(segments: const [ButtonSegment(value: 'cardio', label: Text('Cardio'), icon: Icon(Icons.directions_run)), ButtonSegment(value: 'training', label: Text('Treino'), icon: Icon(Icons.fitness_center))], selected: {_category}, onSelectionChanged: (v) => setState(() { _category = v.first; _type = _category == 'cardio' ? 'Corrida' : 'Musculação'; })),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(initialValue: _type, decoration: const InputDecoration(labelText: 'Atividade', border: OutlineInputBorder()), items: (_category == 'cardio' ? ['Corrida', 'Caminhada', 'Bicicleta', 'Outro'] : ['Musculação', 'Funcional', 'Yoga', 'Outro']).map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(), onChanged: (v) => setState(() => _type = v ?? _type)),
          const SizedBox(height: 12),
          TextFormField(controller: _minutes, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Duração (minutos)', border: OutlineInputBorder()), validator: (v) => (_number(_minutes) > 0) ? null : 'Informe uma duração maior que zero', onChanged: (_) => setState(() {})),
          if (_category == 'cardio') ...[
            const SizedBox(height: 12),
            TextFormField(controller: _distance, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Distância (km)', border: OutlineInputBorder()), onChanged: (_) => setState(() {})),
            if (_number(_distance) > 0 && _number(_minutes) > 0) Padding(padding: const EdgeInsets.only(top: 6), child: Text('Ritmo médio: ${(_number(_minutes) / _number(_distance)).toStringAsFixed(1)} min/km')),
            const SizedBox(height: 12),
            TextFormField(controller: _steps, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Passos por km (opcional)', border: OutlineInputBorder())),
          ],
          const SizedBox(height: 12),
          TextFormField(controller: _weight, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Peso corporal em kg (opcional)', border: OutlineInputBorder()), onChanged: (_) => setState(() {})),
          const SizedBox(height: 12),
          Card(color: Theme.of(context).colorScheme.secondaryContainer, child: Padding(padding: const EdgeInsets.all(14), child: Text('Estimativa: ${_estimate.round()} kcal · estimativa aproximada'))),
          SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text('Usar calorias do relógio ou valor manual'), value: _useManual, onChanged: (v) => setState(() => _useManual = v)),
          if (_useManual) TextFormField(controller: _manual, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Calorias gastas (kcal)', border: OutlineInputBorder()), validator: (v) => _useManual && _number(_manual) <= 0 ? 'Informe as calorias' : null),
          const SizedBox(height: 16),
          FilledButton(onPressed: _saving ? null : _save, child: Text(_saving ? 'Salvando…' : 'Salvar exercício')),
        ])),
      );

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    final minutes = _number(_minutes);
    final distance = _category == 'cardio' && _distance.text.isNotEmpty ? _number(_distance) : null;
    final steps = _steps.text.isNotEmpty ? _number(_steps) : null;
    final finalKcal = _useManual ? _number(_manual) : _estimate;
    if (widget.initial case final row?) {
      await LocalRepository.instance.updateExercise(row['id'] as int, {'category': _category, 'activity_type': _type, 'duration_minutes': minutes, 'distance_km': distance, 'steps_per_km': steps, 'estimated_kcal': _estimate, 'final_kcal': finalKcal, 'calorie_source': _useManual ? 'manual' : 'estimate'});
    } else {
      await LocalRepository.instance.addExercise(day: DateTime.now(), time: TimeOfDay.now().format(context), category: _category, type: _type, minutes: minutes, distance: distance, stepsPerKm: steps, estimate: _estimate, finalKcal: finalKcal, source: _useManual ? 'manual' : 'estimate');
    }
    if (mounted) Navigator.pop(context, true);
  }
}

class MealListScreen extends StatefulWidget {
  const MealListScreen({super.key});
  @override
  State<MealListScreen> createState() => _MealListScreenState();
}

class _MealListScreenState extends State<MealListScreen> {
  Future<List<Map<String, Object?>>> _load() => LocalRepository.instance.meals(DateTime.now());
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Alimentação')),
        floatingActionButton: FloatingActionButton.extended(onPressed: _add, icon: const Icon(Icons.add), label: const Text('Adicionar refeição')),
        body: FutureBuilder(future: _load(), builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) return const Center(child: CircularProgressIndicator());
          if (snapshot.hasError) return Center(child: Text('Não foi possível carregar: ${snapshot.error}'));
          final rows = snapshot.data ?? [];
          if (rows.isEmpty) return const _EmptyState(icon: Icons.restaurant, title: 'Registre sua primeira refeição', text: 'Adicione alimentos e quantidades. Tudo fica salvo offline no aparelho.');
          return ListView.separated(padding: const EdgeInsets.fromLTRB(16, 12, 16, 96), itemCount: rows.length, separatorBuilder: (_, __) => const SizedBox(height: 8), itemBuilder: (context, i) { final row = rows[i]; return Card(child: ListTile(leading: const CircleAvatar(child: Icon(Icons.restaurant)), title: Text('${row['meal_type']} · ${row['time_of_day']}'), subtitle: Text('${(row['total_kcal'] as num).round()} kcal'), trailing: Wrap(spacing: 0, children: [IconButton(icon: const Icon(Icons.edit_outlined), onPressed: () async { final id = row['id'] as int; final items = await LocalRepository.instance.mealItems(id); if (!context.mounted) return; final saved = await showModalBottomSheet<bool>(context: context, isScrollControlled: true, useSafeArea: true, builder: (_) => _MealForm(initialMeal: row, initialItems: items)); if (saved == true && mounted) setState(() {}); }), IconButton(icon: const Icon(Icons.delete_outline), onPressed: () async { await LocalRepository.instance.deleteMeal(row['id'] as int); setState(() {}); })]))); });
        }),
      );
  Future<void> _add() async { final saved = await showModalBottomSheet<bool>(context: context, isScrollControlled: true, useSafeArea: true, builder: (_) => const _MealForm()); if (saved == true && mounted) setState(() {}); }
}

class _MealForm extends StatefulWidget {
  const _MealForm({this.initialMeal, this.initialItems = const []});
  final Map<String, Object?>? initialMeal;
  final List<Map<String, Object?>> initialItems;
  @override
  State<_MealForm> createState() => _MealFormState();
}

class _MealFormState extends State<_MealForm> {
  final _name = TextEditingController();
  final _quantity = TextEditingController(text: '100');
  final _kcal100 = TextEditingController();
  final _foods = <FoodDraft>[];
  String _mealType = 'Almoço';
  String _source = 'manual';
  double _n(TextEditingController c) => double.tryParse(c.text.replaceAll(',', '.')) ?? 0;
  @override
  void initState() {
    super.initState();
    if (widget.initialMeal case final meal?) {
      _mealType = meal['meal_type'] as String;
      _foods.addAll(widget.initialItems.map((row) => FoodDraft(row['name_snapshot'] as String, (row['quantity'] as num).toDouble(), row['unit'] as String, (row['kcal_per_100_snapshot'] as num?)?.toDouble() ?? 0, (row['calculated_kcal'] as num).toDouble(), source: row['calorie_source'] as String? ?? 'manual')));
    }
  }
  @override
  void dispose() { _name.dispose(); _quantity.dispose(); _kcal100.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => Padding(padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.viewInsetsOf(context).bottom + 20), child: ListView(shrinkWrap: true, children: [
    Text('Adicionar refeição', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)), const SizedBox(height: 16),
    DropdownButtonFormField<String>(initialValue: _mealType, decoration: const InputDecoration(labelText: 'Refeição', border: OutlineInputBorder()), items: ['Café da manhã', 'Lanche da manhã', 'Almoço', 'Café da tarde', 'Jantar', 'Ceia', 'Outro'].map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(), onChanged: (v) => setState(() => _mealType = v ?? _mealType)),
    const SizedBox(height: 12), TextFormField(controller: _name, decoration: const InputDecoration(labelText: 'Alimento', border: OutlineInputBorder())), const SizedBox(height: 12),
    Row(children: [Expanded(child: TextField(controller: _quantity, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Quantidade (g)', border: OutlineInputBorder()))), const SizedBox(width: 10), Expanded(child: TextField(controller: _kcal100, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'kcal por 100 g', border: OutlineInputBorder())))]),
    const SizedBox(height: 8), Text('Informe as calorias conforme o rótulo ou uma fonte de sua confiança.', style: Theme.of(context).textTheme.bodySmall),
    Align(alignment: Alignment.centerLeft, child: OutlinedButton.icon(onPressed: _searchFood, icon: const Icon(Icons.search), label: const Text('Buscar no catálogo offline'))),
    Align(alignment: Alignment.centerLeft, child: TextButton.icon(onPressed: _addFood, icon: const Icon(Icons.add), label: const Text('Adicionar alimento'))),
    ..._foods.map((f) => ListTile(dense: true, title: Text(f.name), subtitle: Text('${f.quantity.toStringAsFixed(0)} g · ${f.kcal.round()} kcal'))),
    const SizedBox(height: 10), FilledButton(onPressed: _foods.isEmpty ? null : _save, child: Text('Salvar refeição · ${_foods.fold<double>(0, (s, f) => s + f.kcal).round()} kcal')),
  ]));
  Future<void> _searchFood() async {
    final product = await showDialog<FoodCatalogItem>(context: context, builder: (_) => const _FoodSearchDialog());
    if (product == null || !mounted) return;
    setState(() { _name.text = product.name; _kcal100.text = product.kcalPer100.toStringAsFixed(1); _source = 'Estimativa do caloriasFit'; });
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Estimativa local carregada. Confira e ajuste se necessário.')));
  }
  void _addFood() { if (_name.text.trim().isEmpty || _n(_quantity) <= 0 || _n(_kcal100) < 0) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Preencha alimento, quantidade e calorias por 100 g.'))); return; } final q = _n(_quantity), base = _n(_kcal100); setState(() { _foods.add(FoodDraft(_name.text.trim(), q, 'g', base, q * base / 100, source: _source)); _name.clear(); _quantity.text = '100'; _kcal100.clear(); _source = 'manual'; }); }
  Future<void> _save() async {
    if (widget.initialMeal case final meal?) {
      await LocalRepository.instance.updateMeal(meal['id'] as int, mealType: _mealType, foods: _foods);
    } else {
      await LocalRepository.instance.addMeal(day: DateTime.now(), time: TimeOfDay.now().format(context), type: _mealType, foods: _foods);
    }
    if (mounted) Navigator.pop(context, true);
  }
}

class _FoodSearchDialog extends StatefulWidget {
  const _FoodSearchDialog();
  @override
  State<_FoodSearchDialog> createState() => _FoodSearchDialogState();
}

class _FoodSearchDialogState extends State<_FoodSearchDialog> {
  final _query = TextEditingController();
  bool _loading = false;
  String? _message;
  List<FoodCatalogItem> _results = [];
  @override
  void dispose() { _query.dispose(); super.dispose(); }
  Future<void> _search() async {
    if (_query.text.trim().isEmpty) { setState(() => _message = 'Digite o nome de um alimento.'); return; }
    setState(() { _loading = true; _message = null; });
    try {
      _results = await FoodCatalog.instance.search(_query.text.trim());
      if (_results.isEmpty) _message = 'Nenhum alimento com calorias foi encontrado.';
    } catch (_) { _message = 'Busca indisponível. Você ainda pode cadastrar manualmente.'; }
    if (mounted) setState(() => _loading = false);
  }
  @override
  Widget build(BuildContext context) => AlertDialog(title: const Text('Catálogo offline'), content: SizedBox(width: 420, child: Column(mainAxisSize: MainAxisSize.min, children: [TextField(controller: _query, autofocus: true, decoration: const InputDecoration(hintText: 'Ex.: arroz, banana, frango'), onSubmitted: (_) => _search()), const SizedBox(height: 10), FilledButton.tonalIcon(onPressed: _loading ? null : _search, icon: const Icon(Icons.search), label: const Text('Pesquisar')), if (_loading) const Padding(padding: EdgeInsets.all(12), child: CircularProgressIndicator()), if (_message != null) Padding(padding: const EdgeInsets.all(8), child: Text(_message!)), if (_results.isNotEmpty) SizedBox(height: 260, child: ListView.builder(itemCount: _results.length, itemBuilder: (context, index) { final item = _results[index]; return ListTile(title: Text(item.name), subtitle: Text('${item.kcalPer100.round()} kcal/100 g · estimativa'), onTap: () => Navigator.pop(context, item)); }))])), actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar'))]);
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.icon, required this.title, required this.text});
  final IconData icon; final String title; final String text;
  @override
  Widget build(BuildContext context) => Center(child: Padding(padding: const EdgeInsets.all(28), child: Column(mainAxisSize: MainAxisSize.min, children: [Icon(icon, size: 48, color: Theme.of(context).colorScheme.primary), const SizedBox(height: 14), Text(title, style: Theme.of(context).textTheme.titleLarge, textAlign: TextAlign.center), const SizedBox(height: 8), Text(text, textAlign: TextAlign.center)])));
}
