import 'package:flutter/material.dart';
import '../../config/app_theme.dart';
import '../../models/item.dart';
import '../../models/match_result.dart';
import '../../services/matching_service.dart';
import '../../widgets/match_card.dart';
import '../../widgets/empty_state_widget.dart';
import '../items/item_detail_screen.dart';

class MatchingScreen extends StatefulWidget {
  final Item? referenceItem;

  const MatchingScreen({
    super.key,
    this.referenceItem,
  });

  @override
  State<MatchingScreen> createState() => _MatchingScreenState();
}

class _MatchingScreenState extends State<MatchingScreen> {
  List<MatchResult> _matches = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadMatches();
  }

  Future<void> _loadMatches() async {
    setState(() => _isLoading = true);
    final results = await MatchingService.getMatches(referenceItem: widget.referenceItem);
    if (mounted) {
      setState(() {
        _matches = results;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasReference = widget.referenceItem != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(hasReference ? 'Correspondances de l\'annonce' : 'Matching Intelligent (SOAP)'),
      ),
      body: Column(
        children: [
          // En-tête explicatif SOAP
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(
                        color: AppTheme.accentColor,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.auto_awesome, color: AppTheme.primaryColor, size: 20),
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Service SOAP Matching',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppTheme.textPrimary),
                          ),
                          Text(
                            'Algorithme de comparaison multicritère (Catégorie, Mots-clés, Lieu, Date)',
                            style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (hasReference) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceColor,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppTheme.dividerColor),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.info_outline, size: 16, color: AppTheme.primaryColor),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Matching pour : "${widget.referenceItem!.title}" (${widget.referenceItem!.isLost ? 'Perdu' : 'Trouvé'})',
                            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          const Divider(height: 1, color: AppTheme.dividerColor),

          // Liste des résultats
          Expanded(
            child: RefreshIndicator(
              onRefresh: _loadMatches,
              color: AppTheme.primaryColor,
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator(color: AppTheme.primaryColor))
                  : _matches.isEmpty
                      ? const EmptyStateWidget(
                          icon: Icons.auto_awesome_outlined,
                          title: 'Aucune correspondance décelée',
                          message: 'L\'algorithme n\'a pas trouvé d\'objets similaires avec un score suffisant pour le moment.',
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: _matches.length,
                          itemBuilder: (context, index) {
                            final match = _matches[index];
                            return MatchCard(
                              match: match,
                              onTap: () {
                                // Ouvre l'objet trouvé ou l'objet perdu
                                final target = (widget.referenceItem != null && widget.referenceItem!.isLost)
                                    ? match.foundItem
                                    : match.lostItem;
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (_) => ItemDetailScreen(item: target)),
                                );
                              },
                            );
                          },
                        ),
            ),
          ),
        ],
      ),
    );
  }
}
