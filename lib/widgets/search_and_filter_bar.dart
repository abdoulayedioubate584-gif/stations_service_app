import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/search_filter_provider.dart';
import '../config/app_colors.dart';

/// Liste des types de carburant
final fuelTypesProvider = Provider<List<String>>((ref) {
  return ['Essence', 'Diesel', 'GPL'];
});

/// Widget pour la barre de recherche et le filtrage
class SearchAndFilterBar extends ConsumerWidget {
  final TextEditingController searchController;

  const SearchAndFilterBar({
    Key? key,
    required this.searchController,
  }) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fuelTypes = ref.watch(fuelTypesProvider);
    final selectedFuel = ref.watch(fuelFilterProvider);

    return Container(
      color: Colors.grey[50],
      padding: const EdgeInsets.all(8.0),
      child: Column(
        children: [
          // Barre de recherche
          SizedBox(
            height: 44,
            child: ValueListenableBuilder<TextEditingValue>(
              valueListenable: searchController,
              builder: (context, value, _) {
                return TextField(
                  controller: searchController,
                  decoration: InputDecoration(
                    hintText: 'Rechercher...',
                    isDense: true,
                    prefixIcon: const Icon(
                      Icons.search,
                      color: AppColors.primary,
                      size: 20,
                    ),
                    suffixIcon: value.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, size: 18),
                            visualDensity: VisualDensity.compact,
                            onPressed: () {
                              searchController.clear();
                              ref.read(searchQueryProvider.notifier).state = '';
                            },
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey[300]!),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey[300]!),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide:
                          const BorderSide(color: AppColors.primary, width: 2),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                  ),
                  onChanged: (value) {
                    ref.read(searchQueryProvider.notifier).state = value;
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 8),

          // Filtre par carburant
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                // Bouton "Tous"
                Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: FilterChip(
                    label: const Text('Tous'),
                    selected: selectedFuel == null,
                    onSelected: (selected) {
                      ref.read(fuelFilterProvider.notifier).state = null;
                    },
                    selectedColor: AppColors.primary.withAlpha(51),
                    checkmarkColor: AppColors.primary,
                    labelStyle: TextStyle(
                      color: selectedFuel == null
                          ? AppColors.primary
                          : Colors.grey[700],
                      fontWeight: selectedFuel == null
                          ? FontWeight.bold
                          : FontWeight.normal,
                    ),
                  ),
                ),

                // Chips pour chaque type de carburant
                ...fuelTypes.map(
                  (fuel) => Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: FilterChip(
                      label: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.local_gas_station,
                            size: 16,
                            color: selectedFuel == fuel
                                ? AppColors.primary
                                : Colors.grey[600],
                          ),
                          const SizedBox(width: 4),
                          Text(fuel),
                        ],
                      ),
                      selected: selectedFuel == fuel,
                      onSelected: (selected) {
                        if (selected) {
                          ref.read(fuelFilterProvider.notifier).state = fuel;
                        } else {
                          ref.read(fuelFilterProvider.notifier).state = null;
                        }
                      },
                      selectedColor: AppColors.secondary.withAlpha(51),
                      checkmarkColor: AppColors.secondary,
                      labelStyle: TextStyle(
                        color: selectedFuel == fuel
                            ? AppColors.secondary
                            : Colors.grey[700],
                        fontWeight: selectedFuel == fuel
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
