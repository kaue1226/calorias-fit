import 'package:flutter/material.dart';

import '../data/local_repository.dart';
import '../data/backup_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _age = TextEditingController();
  final _weight = TextEditingController();
  final _fat = TextEditingController();
  String? _gender;
  int _target = 3;
  Map<String, int> _streak = const {'activeDays': 0, 'target': 3, 'streakWeeks': 0};
  bool _loading = true;

  @override
  void initState() { super.initState(); _load(); }
  @override
  void dispose() { _age.dispose(); _weight.dispose(); _fat.dispose(); super.dispose(); }

  Future<void> _load() async {
    final repo = LocalRepository.instance;
    final profile = await repo.bodyProfile();
    final target = await repo.weeklyTarget();
    final streak = await repo.streakStatus();
    if (!mounted) return;
    setState(() {
      _age.text = profile['age_years']?.toString() ?? '';
      _weight.text = profile['weight_kg']?.toString() ?? '';
      _fat.text = profile['body_fat_percent']?.toString() ?? '';
      _gender = profile['gender'] as String?;
      _target = target;
      _streak = streak;
      _loading = false;
    });
  }

  double? _optionalNumber(String value) => value.trim().isEmpty ? null : double.tryParse(value.replaceAll(',', '.'));

  Future<void> _saveProfile() async {
    final age = _age.text.trim().isEmpty ? null : int.tryParse(_age.text.trim());
    final weight = _optionalNumber(_weight.text);
    final fat = _optionalNumber(_fat.text);
    if ((_age.text.isNotEmpty && (age == null || age < 13 || age > 120)) || (_weight.text.isNotEmpty && (weight == null || weight <= 0 || weight > 500)) || (_fat.text.isNotEmpty && (fat == null || fat < 0 || fat > 80))) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Confira idade, peso e percentual. Os campos podem ficar vazios.')));
      return;
    }
    await LocalRepository.instance.saveBodyProfile(age: age, gender: _gender, weightKg: weight, bodyFatPercent: fat);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Informações salvas neste aparelho.')));
  }

  Future<void> _saveTarget(int value) async {
    await LocalRepository.instance.setWeeklyTarget(value);
    await _load();
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Nova meta começa na próxima semana.')));
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    if (_loading) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    final target = _streak['target'] ?? _target;
    final active = _streak['activeDays'] ?? 0;
    final progress = (active / target).clamp(0.0, 1.0);
    return Scaffold(
      appBar: AppBar(title: const Text('Perfil')),
      body: ListView(padding: const EdgeInsets.fromLTRB(18, 8, 18, 28), children: [
        Card(color: colors.primaryContainer, child: Padding(padding: const EdgeInsets.all(18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [Icon(Icons.local_fire_department_rounded, color: colors.onPrimaryContainer), const SizedBox(width: 8), Text('Minha ofensiva', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold, color: colors.onPrimaryContainer))]),
          const SizedBox(height: 8),
          Text('${_streak['streakWeeks']} ${(_streak['streakWeeks'] ?? 0) == 1 ? 'semana' : 'semanas'} de ofensiva', style: Theme.of(context).textTheme.titleMedium?.copyWith(color: colors.onPrimaryContainer)),
          const SizedBox(height: 10),
          Text('$active de $target dias ativos nesta semana', style: TextStyle(color: colors.onPrimaryContainer)),
          const SizedBox(height: 8), LinearProgressIndicator(value: progress, minHeight: 9, borderRadius: BorderRadius.circular(10)),
          const SizedBox(height: 12),
          DropdownButtonFormField<int>(initialValue: _target, decoration: const InputDecoration(labelText: 'Minha meta semanal', border: OutlineInputBorder()), items: List.generate(7, (i) => DropdownMenuItem(value: i + 1, child: Text('${i + 1} ${i == 0 ? 'dia' : 'dias'} por semana'))), onChanged: (value) { if (value != null && value != _target) { setState(() => _target = value); _saveTarget(value); } }),
          const SizedBox(height: 8), Text('Cardio e treino contam. O descanso não é falha; sua meta vale por semana.', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: colors.onPrimaryContainer)),
        ]))),
        const SizedBox(height: 18),
        Text('Meu corpo', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 4), const Text('Tudo é opcional e fica salvo somente neste aparelho.'),
        const SizedBox(height: 14),
        TextField(controller: _age, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Idade (anos)', border: OutlineInputBorder())),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(initialValue: _gender, decoration: const InputDecoration(labelText: 'Gênero (opcional)', border: OutlineInputBorder()), items: const [DropdownMenuItem(value: 'Mulher', child: Text('Mulher')), DropdownMenuItem(value: 'Homem', child: Text('Homem')), DropdownMenuItem(value: 'Não binário', child: Text('Não binário')), DropdownMenuItem(value: 'Prefiro não informar', child: Text('Prefiro não informar'))], onChanged: (value) => setState(() => _gender = value)),
        const SizedBox(height: 12),
        TextField(controller: _weight, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Peso atual (kg)', border: OutlineInputBorder())),
        const SizedBox(height: 12),
        TextField(controller: _fat, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Gordura corporal (%)', border: OutlineInputBorder())),
        const SizedBox(height: 14),
        FilledButton.icon(onPressed: _saveProfile, icon: const Icon(Icons.save_outlined), label: const Text('Salvar informações')),
        const SizedBox(height: 24),
        Text('Backup local', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        const Text('Exporte seus registros para guardar ou transferir para outro aparelho.'),
        const SizedBox(height: 10),
        OutlinedButton.icon(onPressed: _exportBackup, icon: const Icon(Icons.file_download_outlined), label: const Text('Exportar backup')),
        OutlinedButton.icon(onPressed: _importBackup, icon: const Icon(Icons.file_upload_outlined), label: const Text('Restaurar backup')),
      ]),
    );
  }

  Future<void> _exportBackup() async {
    try {
      final saved = await BackupService.instance.exportBackup();
      if (mounted && saved) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Backup exportado.')));
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Não foi possível exportar: $error')));
    }
  }

  Future<void> _importBackup() async {
    final confirm = await showDialog<bool>(context: context, builder: (context) => AlertDialog(title: const Text('Restaurar backup?'), content: const Text('Os dados atuais serão substituídos pelo conteúdo do backup.'), actions: [TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')), FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Restaurar'))]));
    if (confirm != true) return;
    try {
      final restored = await BackupService.instance.importBackup();
      if (!mounted) return;
      if (restored) { await _load(); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Backup restaurado.'))); }
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Não foi possível restaurar: $error')));
    }
  }
}
