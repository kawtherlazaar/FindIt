import 'package:flutter/material.dart';
import '../../config.dart';
import '../../config/app_theme.dart';
import '../../models/app_user.dart';
import '../../services/user_service.dart';
import '../../services/chat_service.dart';
import '../chat/chat_screen.dart';

class PublicProfileScreen extends StatefulWidget {
  final int userId;
  final AppUser? initialUser;

  const PublicProfileScreen({
    super.key,
    required this.userId,
    this.initialUser,
  });

  @override
  State<PublicProfileScreen> createState() => _PublicProfileScreenState();
}

class _PublicProfileScreenState extends State<PublicProfileScreen> {
  AppUser? _user;
  bool _isLoading = true;
  bool _isConnecting = false;

  @override
  void initState() {
    super.initState();
    _user = widget.initialUser;
    _loadUser();
  }

  Future<void> _loadUser() async {
    final fetched = await UserService.getPublicProfile(widget.userId);
    if (mounted) {
      setState(() {
        if (fetched != null) _user = fetched;
        _isLoading = false;
      });
    }
  }

  Future<void> _startChat() async {
    if (_user?.id == null) return;
    setState(() => _isConnecting = true);

    try {
      final conv = await ChatService.startOrCreateConversation(
        targetUserId: _user!.id!,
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
      if (mounted) setState(() => _isConnecting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = _user ?? widget.initialUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil utilisateur'),
      ),
      body: _isLoading && user == null
          ? const Center(child: CircularProgressIndicator(color: AppTheme.primaryColor))
          : user == null
              ? const Center(child: Text('Utilisateur introuvable'))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      const SizedBox(height: 12),
                      // Photo de profil grandes dimensions
                      Builder(
                        builder: (context) {
                          final avatarUrl = AppConfig.getImageUrl(user.avatarUrl);
                          return Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: AppTheme.primaryColor, width: 3),
                              boxShadow: [
                                BoxShadow(
                                  color: AppTheme.primaryColor.withOpacity(0.15),
                                  blurRadius: 16,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: CircleAvatar(
                              radius: 54,
                              backgroundColor: AppTheme.accentColor,
                              backgroundImage: avatarUrl != null ? NetworkImage(avatarUrl) : null,
                              child: avatarUrl == null
                                  ? Text(
                                      user.fullName.isNotEmpty ? user.fullName[0].toUpperCase() : 'U',
                                      style: const TextStyle(
                                        fontSize: 42,
                                        fontWeight: FontWeight.bold,
                                        color: AppTheme.primaryColor,
                                      ),
                                    )
                                  : null,
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 16),

                      // Nom complet
                      Text(
                        user.fullName,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),

                      // Username avec pill
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppTheme.accentColor,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          user.formattedUsername,
                          style: const TextStyle(
                            color: AppTheme.primaryColor,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Carte d'informations publiques
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppTheme.dividerColor),
                        ),
                        child: Column(
                          children: [
                            _buildInfoRow(
                              icon: Icons.lock_outline,
                              label: 'Adresse email',
                              value: '• • • • • • • • (Privé)',
                              valueColor: AppTheme.textSecondary,
                            ),
                            const Divider(height: 24, color: AppTheme.dividerColor),
                            _buildInfoRow(
                              icon: Icons.calendar_month_outlined,
                              label: 'Membre depuis',
                              value: user.createdAt ?? 'Récemment rejoint',
                            ),
                            const Divider(height: 24, color: AppTheme.dividerColor),
                            _buildInfoRow(
                              icon: Icons.verified_user_outlined,
                              label: 'Statut du compte',
                              value: 'Membre actif FindIt',
                              valueColor: AppTheme.primaryColor,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 32),

                      // Bouton "Contacter"
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.primaryColor,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            elevation: 2,
                          ),
                          onPressed: _isConnecting ? null : _startChat,
                          icon: _isConnecting
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                )
                              : const Icon(Icons.chat_bubble_outline),
                          label: Text(
                            _isConnecting ? 'Ouverture...' : 'Contacter @${user.username}',
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
    Color valueColor = AppTheme.textPrimary,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppTheme.surfaceColor,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: AppTheme.primaryColor, size: 20),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: valueColor),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
