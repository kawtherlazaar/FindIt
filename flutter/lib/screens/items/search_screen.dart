import 'package:flutter/material.dart';
import '../../config/app_theme.dart';
import '../../models/item.dart';
import '../../models/category.dart';
import '../../services/item_service.dart';
import '../../widgets/item_card.dart';
import '../../widgets/category_chip.dart';
import '../../widgets/empty_state_widget.dart';
import 'item_detail_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _keywordController = TextEditingController();
  final _areaController = TextEditingController();

  String _typeFilter = 'ALL'; // ALL, LOST, FOUND
  int? _selectedCategoryId;

  List<Item> _results = [];
  bool _isLoading = false;
  bool _hasSearched = false;

  @override
  void initState() {
    super.initState();
    _performSearch();
  }

  @override
  void dispose() {
    _keywordController.dispose();
    _areaController.dispose();
    super.dispose();
  }

  Future<void> _performSearch() async {
    setState(() {
      _isLoading = true;
      _hasSearched = true;
    });

    final String? type = _typeFilter == 'ALL' ? null : _typeFilter;

    final results = await ItemService.getItems(
      keyword: _keywordController.text.trim(),
      type: type,
      categoryId: _selectedCategoryId,
      area: _areaController.text.trim(),
    );

    if (mounted) {
      setState(() {
        _results = results;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Recherche d\'objets'),
      ),
      body: Column(
        children: [
          // Filtres de recherche
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: Column(
              children: [
                // Mot-clé
                TextField(
                  controller: _keywordController,
                  decoration: InputDecoration(
                    hintText: 'Rechercher par mot-clé (ex: iPhone, Clés...)',
                    prefixIcon: const Icon(Icons.search, color: AppTheme.primaryColor),
                    suffixIcon: _keywordController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _keywordController.clear();
                              _performSearch();
                            },
                          )
                        : null,
                  ),
                  onSubmitted: (_) => _performSearch(),
                ),
                const SizedBox(height: 12),

                // Filtres Type & Zone
                Row(
                  children: [
                    // Type dropdown
                    Expanded(
                      flex: 4,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: AppTheme.surfaceColor,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppTheme.dividerColor),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _typeFilter,
                            isExpanded: true,
                            items: const [
                              DropdownMenuItem(value: 'ALL', child: Text('Tous les types')),
                              DropdownMenuItem(value: 'LOST', child: Text('Perdus')),
                              DropdownMenuItem(value: 'FOUND', child: Text('Trouvés')),
                            ],
                            onChanged: (val) {
                              if (val != null) {
                                setState(() => _typeFilter = val);
                                _performSearch();
                              }
                            },
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Zone input
                    Expanded(
                      flex: 5,
                      child: TextField(
                        controller: _areaController,
                        decoration: const InputDecoration(
                          hintText: 'Lieu / Zone',
                          prefixIcon: Icon(Icons.location_on_outlined, size: 18),
                          contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                        ),
                        onSubmitted: (_) => _performSearch(),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Puces de catégories
                SizedBox(
                  height: 36,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: ItemCategory.defaultCategories.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final cat = ItemCategory.defaultCategories[index];
                      final isSelected = _selectedCategoryId == cat.id;
                      return CategoryChip(
                        category: cat,
                        isSelected: isSelected,
                        onTap: () {
                          setState(() {
                            _selectedCategoryId = isSelected ? null : cat.id;
                          });
                          _performSearch();
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppTheme.dividerColor),

          // Liste de résultats
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: AppTheme.primaryColor))
                : _results.isEmpty && _hasSearched
                    ? const EmptyStateWidget(
                        icon: Icons.search_off,
                        title: 'Aucun résultat trouvé',
                        message: 'Essayez de modifier vos termes de recherche ou réinitialisez les filtres.',
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _results.length,
                        itemBuilder: (context, index) {
                          final item = _results[index];
                          return ItemCard(
                            item: item,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => ItemDetailScreen(item: item)),
                              );
                            },
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
