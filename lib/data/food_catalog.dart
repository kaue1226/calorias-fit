import 'local_repository.dart';

class FoodCatalogItem {
  const FoodCatalogItem({required this.id, required this.name, required this.kcalPer100, this.brand});
  final int id;
  final String name;
  final String? brand;
  final double kcalPer100;
}

class FoodCatalog {
  FoodCatalog._();
  static final instance = FoodCatalog._();

  Future<List<FoodCatalogItem>> search(String term) async {
    final rows = await LocalRepository.instance.searchFoods(term);
    return [
      for (final row in rows)
        if (row['kcal_per_100'] != null)
          FoodCatalogItem(id: row['id'] as int, name: row['name'] as String, brand: row['brand'] as String?, kcalPer100: (row['kcal_per_100'] as num).toDouble()),
    ];
  }
}
