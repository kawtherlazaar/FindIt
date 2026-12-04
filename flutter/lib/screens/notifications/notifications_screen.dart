import 'package:flutter/material.dart';
import '../../config/app_theme.dart';
import '../../models/app_notification.dart';
import '../../services/notification_service.dart';
import '../../widgets/empty_state_widget.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  List<AppNotification> _notifications = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  Future<void> _loadNotifications() async {
    setState(() => _isLoading = true);
    final list = await NotificationService.getNotifications();
    if (mounted) {
      setState(() {
        _notifications = list;
        _isLoading = false;
      });
    }
  }

  Future<void> _markAllRead() async {
    await NotificationService.markAllAsRead();
    _loadNotifications();
  }

  IconData _getIconForType(String type) {
    switch (type) {
      case 'MATCH':
        return Icons.auto_awesome;
      case 'CLAIM':
        return Icons.front_hand_outlined;
      case 'SYSTEM':
      default:
        return Icons.notifications_none;
    }
  }

  Color _getColorForType(String type) {
    switch (type) {
      case 'MATCH':
        return AppTheme.primaryColor;
      case 'CLAIM':
        return Colors.orange;
      case 'SYSTEM':
      default:
        return Colors.blue;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          if (_notifications.any((n) => !n.isRead))
            TextButton(
              onPressed: _markAllRead,
              child: const Text('Tout lire'),
            ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadNotifications,
        color: AppTheme.primaryColor,
        child: _isLoading
            ? const Center(child: CircularProgressIndicator(color: AppTheme.primaryColor))
            : _notifications.isEmpty
                ? const EmptyStateWidget(
                    icon: Icons.notifications_off_outlined,
                    title: 'Aucune notification',
                    message: 'Vous serez averti ici en cas de nouvelles correspondances ou réclamations.',
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _notifications.length,
                    itemBuilder: (context, index) {
                      final n = _notifications[index];
                      final iconColor = _getColorForType(n.type);

                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        color: n.isRead ? Colors.white : AppTheme.accentColor.withOpacity(0.3),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          leading: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: iconColor.withOpacity(0.12),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(_getIconForType(n.type), color: iconColor, size: 20),
                          ),
                          title: Text(
                            n.title,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: n.isRead ? FontWeight.w600 : FontWeight.bold,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 4),
                              Text(
                                n.body,
                                style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                n.date,
                                style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                              ),
                            ],
                          ),
                          onTap: () async {
                            await NotificationService.markAsRead(n.id);
                            _loadNotifications();
                          },
                        ),
                      );
                    },
                  ),
      ),
    );
  }
}
