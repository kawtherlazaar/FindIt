import 'package:flutter/material.dart';
import '../../config/app_theme.dart';
import '../../models/item.dart';
import '../../models/category.dart';
import '../../services/api_service.dart';
import '../../services/item_service.dart';
import '../../widgets/item_card.dart';
import '../../widgets/section_header.dart';
import '../../widgets/category_chip.dart';
import '../../widgets/message_notification_badge.dart';
import '../items/add_item_screen.dart';
import '../items/item_detail_screen.dart';
import '../items/search_screen.dart';
import '../chat/conversations_list_screen.dart';

class HomeScreen extends StatefulWidget {
  final Function(int)? onNavigateTab;

  const HomeScreen({super.key, this.onNavigateTab});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _userName = 'Utilisateur';
  List<Item> _recentItems = [];
  bool _isLoading = true;
  int? _selectedCategoryId;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final name = await ApiService.getUserName();
    if (name != null && name.isNotEmpty) {
      _userName = name;
    }
    final items = await ItemService.getItems(categoryId: _selectedCategoryId);
    if (mounted) {
      setState(() {
        _recentItems = items;
        _isLoading = false;
      });
    }
  }

  void _onCategorySelected(int categoryId) {
    setState(() {
      if (_selectedCategoryId == categoryId) {
        _selectedCategoryId = null;
      } else {
        _selectedCategoryId = categoryId;
      }
    });
    _loadData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppTheme.accentColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.travel_explore, color: AppTheme.primaryColor, size: 24),
            ),
            const SizedBox(width: 10),
            const Text(
              'FindIt',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22, color: AppTheme.primaryColor),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: AppTheme.textPrimary),
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const SearchScreen()));
            },
          ),
          MessageNotificationBadge(
            onTap: () {
              if (widget.onNavigateTab != null) {
                widget.onNavigateTab!(3); // Aller vers l'onglet Messages
              } else {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ConversationsListScreen()),
                );
              }
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadData,
        color: AppTheme.primaryColor,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Message de bienvenue & Bannière
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppTheme.primaryColor, AppTheme.primaryDark],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.primaryColor.withOpacity(0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Bonjour, $_userName 👋',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Avez-vous perdu ou trouvé un objet aujourd\'hui ?',
                      style: TextStyle(fontSize: 14, color: Colors.white70),
                    ),
                    const SizedBox(height: 18),
                    // Barre de recherche dans la bannière
                    GestureDetector(
                      onTap: () {
                        Navigator.push(context, MaterialPageRoute(builder: (_) => const SearchScreen()));
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.search, color: AppTheme.textSecondary, size: 20),
                            SizedBox(width: 10),
                            Text(
                              'Rechercher un objet, un lieu...',
                              style: TextStyle(color: AppTheme.textSecondary, fontSize: 14),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Raccourcis d'accès rapide (Objet Perdu / Objet Trouvé)
              Row(
                children: [
                  Expanded(
                    child: _buildQuickActionButton(
                      context,
                      title: 'J\'ai perdu',
                      subtitle: 'Publier une annonce',
                      icon: Icons.search_off_rounded,
                      color: const Color(0xFFE53935),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const AddItemScreen(initialType: 'LOST')),
                        ).then((_) => _loadData());
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildQuickActionButton(
                      context,
                      title: 'J\'ai trouvé',
                      subtitle: 'Signaler un objet',
                      icon: Icons.check_circle_rounded,
                      color: AppTheme.primaryColor,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const AddItemScreen(initialType: 'FOUND')),
                        ).then((_) => _loadData());
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Catégories
              SectionHeader(
                title: 'Catégories',
                actionText: _selectedCategoryId != null ? 'Tout réinitialiser' : null,
                onActionTap: () {
                  setState(() => _selectedCategoryId = null);
                  _loadData();
                },
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 42,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: ItemCategory.defaultCategories.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final cat = ItemCategory.defaultCategories[index];
                    return CategoryChip(
                      category: cat,
                      isSelected: _selectedCategoryId == cat.id,
                      onTap: () => _onCategorySelected(cat.id),
                    );
                  },
                ),
              ),
              const SizedBox(height: 24),

              // Dernières annonces
              SectionHeader(
                title: 'Dernières annonces',
                actionText: 'Voir tout',
                onActionTap: () {
                  if (widget.onNavigateTab != null) {
                    widget.onNavigateTab!(1); // Onglet Objets
                  }
                },
              ),
              const SizedBox(height: 12),

              _isLoading
                  ? const Padding(
                      padding: EdgeInsets.all(32),
                      child: Center(
                        child: CircularProgressIndicator(color: AppTheme.primaryColor),
                      ),
                    )
                  : _recentItems.isEmpty
                      ? Container(
                          padding: const EdgeInsets.all(24),
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppTheme.dividerColor),
                          ),
                          child: const Column(
                            children: [
                              Icon(Icons.inbox, size: 40, color: AppTheme.textSecondary),
                              SizedBox(height: 8),
                              Text(
                                'Aucune annonce récente dans cette catégorie.',
                                style: TextStyle(color: AppTheme.textSecondary),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _recentItems.length,
                          itemBuilder: (context, index) {
                            final item = _recentItems[index];
                            return ItemCard(
                              item: item,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => ItemDetailScreen(item: item),
                                  ),
                                );
                              },
                            );
                          },
                        ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickActionButton(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.dividerColor),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: const TextStyle(
                fontSize: 12,
                color: AppTheme.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
