import 'package:flutter/material.dart';
import '../../config.dart';
import '../../config/app_theme.dart';
import '../../models/item.dart';
import '../../models/category.dart';
import '../../models/app_user.dart';
import '../../services/api_service.dart';
import '../../services/item_service.dart';
import '../../services/claim_service.dart';
import '../../services/user_service.dart';
import '../../services/chat_service.dart';
import '../../widgets/custom_button.dart';
import '../matching/matching_screen.dart';
import '../chat/chat_screen.dart';
import '../users/public_profile_screen.dart';

class ItemDetailScreen extends StatefulWidget {
  final Item item;

  const ItemDetailScreen({super.key, required this.item});

  @override
  State<ItemDetailScreen> createState() => _ItemDetailScreenState();
}

class _ItemDetailScreenState extends State<ItemDetailScreen> {
  late Item _item;
  String? _currentUserEmail;
  bool _isOwner = false;
  bool _isLoading = false;
  bool _isContacting = false;

  @override
  void initState() {
    super.initState();
    _item = widget.item;
    _checkOwner();
  }

  Future<void> _checkOwner() async {
    final email = await ApiService.getUserEmail();
    setState(() {
      _currentUserEmail = email;
      _isOwner = (_item.userEmail != null && email != null && _item.userEmail == email);
    });
  }

  Future<void> _contactAuthor() async {
    setState(() => _isContacting = true);
    try {
      int? targetId = _item.userId;

      if (targetId == null) {
        List<AppUser> users = [];
        if (_item.userEmail != null && _item.userEmail!.isNotEmpty) {
          users = await UserService.searchUsers(_item.userEmail!);
        }
        if (users.isEmpty && _item.userFullName != null) {
          users = await UserService.searchUsers(_item.userFullName!);
        }
        if (users.isNotEmpty && users.first.id != null) {
          targetId = users.first.id!;
        }
      }

      if (targetId == null) {
        throw Exception('Impossible d\'identifier l\'auteur de cet objet.');
      }

      final conv = await ChatService.startOrCreateConversation(
        targetUserId: targetId,
        itemId: _item.id,
        initialMessage: 'Bonjour, je vous contacte concernant votre annonce : ${_item.title}',
      );

      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => ChatScreen(conversation: conv)),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceAll('Exception: ', '')),
            backgroundColor: AppTheme.errorColor,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isContacting = false);
    }
  }

  Future<void> _handleClaim() async {
    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Faire une réclamation'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Décrivez en détail les preuves de propriété de cet objet pour contacter l\'auteur :',
              style: TextStyle(fontSize: 13, color: AppTheme.textSecondary),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              maxLines: 4,
              decoration: const InputDecoration(
                hintText: 'Ex: Numéro de série, contenu exact, signe particulier...',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, controller.text),
            child: const Text('Envoyer'),
          ),
        ],
      ),
    );

    if (result != null && result.trim().isNotEmpty) {
      setState(() => _isLoading = true);
      try {
        await ClaimService.createClaim(
          itemId: _item.id ?? 0,
          itemTitle: _item.title,
          itemType: _item.type,
          message: result.trim(),
        );
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Votre réclamation a été transmise avec succès !'),
              backgroundColor: AppTheme.primaryColor,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Erreur : $e'), backgroundColor: AppTheme.errorColor),
          );
        }
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _handleCloseItem() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Fermer l\'annonce'),
        content: const Text('Voulez-vous marquer cet objet comme retrouvé/résolu ?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Non')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Oui, fermer')),
        ],
      ),
    );

    if (confirm == true && _item.id != null) {
      await ItemService.closeItem(_item.id!);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Annonce fermée avec succès.')),
        );
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final category = ItemCategory.getById(_item.categoryId);
    final isLost = _item.isLost;
    final badgeColor = isLost ? const Color(0xFFE53935) : AppTheme.primaryColor;

    return Scaffold(
      appBar: AppBar(
        title: Text(isLost ? 'Objet Perdu' : 'Objet Trouvé'),
        actions: [
          if (_isOwner && _item.isActive)
            IconButton(
              icon: const Icon(Icons.check_circle_outline, color: AppTheme.primaryColor),
              tooltip: 'Fermer l\'annonce',
              onPressed: _handleCloseItem,
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Type + Statut
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: badgeColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      Icon(isLost ? Icons.search_off : Icons.check_circle, size: 16, color: badgeColor),
                      const SizedBox(width: 6),
                      Text(
                        isLost ? 'OBJET PERDU' : 'OBJET TROUVÉ',
                        style: TextStyle(color: badgeColor, fontWeight: FontWeight.bold, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: _item.isActive ? Colors.green.withOpacity(0.1) : Colors.grey.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _item.isActive ? 'ACTIF' : 'FERMÉ',
                    style: TextStyle(
                      color: _item.isActive ? Colors.green : Colors.grey[700],
                      fontWeight: FontWeight.bold,
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Titre de l'objet
            Text(
              _item.title,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 16),

            // Carte d'informations clés (Catégorie, Date, Lieu)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.dividerColor),
              ),
              child: Column(
                children: [
                  _buildDetailRow(
                    icon: category.icon,
                    label: 'Catégorie',
                    value: category.name,
                  ),
                  const Divider(height: 20, color: AppTheme.dividerColor),
                  _buildDetailRow(
                    icon: Icons.calendar_today_outlined,
                    label: 'Date de l\'événement',
                    value: _item.dateOccurred,
                  ),
                  const Divider(height: 20, color: AppTheme.dividerColor),
                  _buildDetailRow(
                    icon: Icons.location_on_outlined,
                    label: 'Zone / Localisation',
                    value: _item.area,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Description complète
            const Text(
              'Description',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.dividerColor),
              ),
              child: Text(
                _item.description.isNotEmpty ? _item.description : 'Aucune description supplémentaire.',
                style: const TextStyle(fontSize: 14, color: AppTheme.textSecondary, height: 1.5),
              ),
            ),
            const SizedBox(height: 20),

            // Informations sur l'auteur
            const Text(
              'Publié par',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.dividerColor),
              ),
              child: Row(
                children: [
                  Builder(
                    builder: (context) {
                      final avatarUrl = AppConfig.getImageUrl(_item.userAvatarUrl);
                      return CircleAvatar(
                        radius: 22,
                        backgroundColor: AppTheme.accentColor,
                        backgroundImage: avatarUrl != null ? NetworkImage(avatarUrl) : null,
                        child: avatarUrl == null
                            ? Text(
                                (_item.userFullName != null && _item.userFullName!.isNotEmpty)
                                    ? _item.userFullName![0].toUpperCase()
                                    : 'U',
                                style: const TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.bold, fontSize: 16),
                              )
                            : null,
                      );
                    },
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _item.userFullName ?? 'Utilisateur FindIt',
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
                        ),
                        Text(
                          _item.userEmail ?? 'Membre FindIt',
                          style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  if (!_isOwner)
                    IconButton(
                      icon: const Icon(Icons.chat_bubble_outline, color: AppTheme.primaryColor),
                      onPressed: _contactAuthor,
                      tooltip: 'Envoyer un message',
                    ),
                ],
              ),
            ),
            const SizedBox(height: 30),

            // Boutons d'actions principaux
            if (_item.isActive) ...[
              // Bouton Contacter l'utilisateur
              if (!_isOwner) ...[
                CustomButton(
                  text: 'Contacter l\'utilisateur',
                  icon: Icons.chat_bubble_outline,
                  isLoading: _isContacting,
                  onPressed: _contactAuthor,
                ),
                const SizedBox(height: 12),
              ],

              // Bouton Lancer le matching SOAP
              CustomButton(
                text: 'Rechercher des correspondances (Matching SOAP)',
                icon: Icons.auto_awesome,
                isOutlined: !_isOwner,
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => MatchingScreen(referenceItem: _item),
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),

              // Bouton Réclamation si ce n'est pas le propriétaire
              if (!_isOwner)
                CustomButton(
                  text: isLost ? 'J\'ai trouvé cet objet !' : 'Réclamer cet objet',
                  isOutlined: true,
                  isLoading: _isLoading,
                  icon: isLost ? Icons.check_circle_outline : Icons.front_hand_outlined,
                  onPressed: _handleClaim,
                ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow({required IconData icon, required String label, required String value}) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppTheme.primaryColor),
        const SizedBox(width: 12),
        Text(
          label,
          style: const TextStyle(fontSize: 14, color: AppTheme.textSecondary),
        ),
        const Spacer(),
        Text(
          value,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
        ),
      ],
    );
  }
}
