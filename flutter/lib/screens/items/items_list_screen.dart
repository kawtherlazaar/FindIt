import 'package:flutter/material.dart';
import '../../config/app_theme.dart';
import '../../models/item.dart';
import '../../models/category.dart';
import '../../services/item_service.dart';
import '../../widgets/item_card.dart';
import '../../widgets/category_chip.dart';
import '../../widgets/empty_state_widget.dart';
import 'add_item_screen.dart';
import 'item_detail_screen.dart';
import 'search_screen.dart';

class ItemsListScreen extends StatefulWidget {
  const ItemsListScreen({super.key});

  @override
  State<ItemsListScreen> createState() => _ItemsListScreenState();
}

class _ItemsListScreenState extends State<ItemsListScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<Item> _items = [];
  bool _isLoading = true;
  int? _selectedCategoryId;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(_onTabChanged);
    _fetchItems();
  }

  void _onTabChanged() {
    if (_tabController.indexIsChanging) return;
    _fetchItems();
  }

  Future<void> _fetchItems() async {
    setState(() => _isLoading = true);
    String? typeFilter;
    if (_tabController.index == 1) typeFilter = 'LOST';
    if (_tabController.index == 2) typeFilter = 'FOUND';

    final result = await ItemService.getItems(
      type: typeFilter,
      categoryId: _selectedCategoryId,
    );

    if (mounted) {
      setState(() {
        _items = result;
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Toutes les annonces'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const SearchScreen()));
            },
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppTheme.primaryColor,
          unselectedLabelColor: AppTheme.textSecondary,
          indicatorColor: AppTheme.primaryColor,
          indicatorWeight: 3,
          tabs: const [
            Tab(text: 'Tous'),
            Tab(text: 'Perdus'),
            Tab(text: 'Trouvés'),
          ],
        ),
      ),
      body: Column(
        children: [
          // Barre de catégories
          Container(
            padding: const EdgeInsets.symmetric(vertical: 10),
            color: Colors.white,
            child: SizedBox(
              height: 38,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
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
                      _fetchItems();
                    },
                  );
                },
              ),
            ),
          ),
          const Divider(height: 1, color: AppTheme.dividerColor),

          // Liste des items
          Expanded(
            child: RefreshIndicator(
              onRefresh: _fetchItems,
              color: AppTheme.primaryColor,
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator(color: AppTheme.primaryColor))
                  : _items.isEmpty
                      ? EmptyStateWidget(
                          icon: Icons.search_off_rounded,
                          title: 'Aucune annonce trouvée',
                          message: 'Soyez le premier à publier une annonce ou modifiez vos filtres.',
                          buttonText: 'Publier une annonce',
                          onButtonPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const AddItemScreen()),
                            ).then((_) => _fetchItems());
                          },
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: _items.length,
                          itemBuilder: (context, index) {
                            final item = _items[index];
                            return ItemCard(
                              item: item,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (_) => ItemDetailScreen(item: item)),
                                ).then((_) => _fetchItems());
                              },
                            );
                          },
                        ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddItemScreen()),
          ).then((_) => _fetchItems());
        },
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Publier'),
      ),
    );
  }
}
