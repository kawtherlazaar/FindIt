import 'dart:async';
import 'package:flutter/material.dart';
import '../config/app_theme.dart';
import '../services/chat_service.dart';

class MessageNotificationBadge extends StatefulWidget {
  final VoidCallback onTap;
  final Color iconColor;

  const MessageNotificationBadge({
    super.key,
    required this.onTap,
    this.iconColor = AppTheme.textPrimary,
  });

  @override
  State<MessageNotificationBadge> createState() => _MessageNotificationBadgeState();
}

class _MessageNotificationBadgeState extends State<MessageNotificationBadge> {
  int _unreadCount = 0;
  Timer? _pollingTimer;

  @override
  void initState() {
    super.initState();
    _fetchUnreadCount();
    // Rafraîchissement automatique toutes les 4 secondes
    _pollingTimer = Timer.periodic(const Duration(seconds: 4), (_) => _fetchUnreadCount());
  }

  @override
  void dispose() {
    _pollingTimer?.cancel();
    super.dispose();
  }

  Future<void> _fetchUnreadCount() async {
    final count = await ChatService.getUnreadCount();
    if (mounted && count != _unreadCount) {
      setState(() {
        _unreadCount = count;
      });
    }
  }

  String get _badgeText {
    if (_unreadCount > 99) return '99+';
    return '$_unreadCount';
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        IconButton(
          icon: Icon(Icons.chat_bubble_outline, color: widget.iconColor),
          tooltip: 'Messagerie',
          onPressed: () async {
            widget.onTap();
            await _fetchUnreadCount();
          },
        ),
        if (_unreadCount > 0)
          Positioned(
            right: 4,
            top: 4,
            child: IgnorePointer(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.red,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.white, width: 1.5),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                constraints: const BoxConstraints(
                  minWidth: 18,
                  minHeight: 18,
                ),
                child: Text(
                  _badgeText,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
