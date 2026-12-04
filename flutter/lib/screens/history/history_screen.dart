import 'package:flutter/material.dart';
import '../../config/app_theme.dart';
import '../../models/item.dart';
import '../../services/api_service.dart';
import '../../services/item_service.dart';
import '../../widgets/item_card.dart';
import '../../widgets/empty_state_widget.dart';
import '../items/item_detail_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<Item> _myItems = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    setState(() => _isLoading = true);
    final email = await ApiService.getUserEmail();
    final allItems = await ItemService.getItems();
    final filtered = allItems.where((i) => i.userEmail == email || email == null).toList();

    if (mounted) {
      setState(() {
        _myItems = filtered;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Historique de mes annonces'),
      ),
      body: RefreshIndicator(
        onRefresh: _loadHistory,
        color: AppTheme.primaryColor,
        child: _isLoading
            ? const Center(child: CircularProgressIndicator(color: AppTheme.primaryColor))
            : _myItems.isEmpty
                ? const EmptyStateWidget(
                    icon: Icons.history,
                    title: 'Historique vide',
                    message: 'Vous n\'avez encore publié aucune annonce.',
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _myItems.length,
                    itemBuilder: (context, index) {
                      final item = _myItems[index];
                      return ItemCard(
                        item: item,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => ItemDetailScreen(item: item)),
                          ).then((_) => _loadHistory());
                        },
                      );
                    },
                  ),
      ),
    );
  }
}
