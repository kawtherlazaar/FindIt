import '../models/app_notification.dart';

class NotificationService {
  static final List<AppNotification> _notifications = [
    AppNotification(
      id: 1,
      title: 'Correspondance trouvée !',
      body: 'Une nouvelle annonce "Trousseau de clés" correspond à 90% à votre objet perdu.',
      date: 'Aujourd\'hui, 10:30',
      isRead: false,
      type: 'MATCH',
    ),
    AppNotification(
      id: 2,
      title: 'Réclamation acceptée',
      body: 'Votre réclamation pour "Sac à dos ordinateur" a été acceptée par le récepteur.',
      date: 'Hier, 16:45',
      isRead: true,
      type: 'CLAIM',
    ),
    AppNotification(
      id: 3,
      title: 'Bienvenue sur FindIt',
      body: 'Merci de faire partie de la communauté FindIt. Publiez vos objets perdus ou trouvés en quelques clics.',
      date: '2025-02-18',
      isRead: true,
      type: 'SYSTEM',
    ),
  ];

  static Future<List<AppNotification>> getNotifications() async {
    return _notifications;
  }

  static Future<void> markAsRead(int id) async {
    final index = _notifications.indexWhere((n) => n.id == id);
    if (index != -1) {
      final old = _notifications[index];
      _notifications[index] = AppNotification(
        id: old.id,
        title: old.title,
        body: old.body,
        date: old.date,
        isRead: true,
        type: old.type,
      );
    }
  }

  static Future<void> markAllAsRead() async {
    for (int i = 0; i < _notifications.length; i++) {
      final old = _notifications[i];
      _notifications[i] = AppNotification(
        id: old.id,
        title: old.title,
        body: old.body,
        date: old.date,
        isRead: true,
        type: old.type,
      );
    }
  }
}
