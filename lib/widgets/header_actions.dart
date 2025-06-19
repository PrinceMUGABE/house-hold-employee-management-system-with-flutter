// widgets/header_actions.dart
import 'package:flutter/material.dart';

class HeaderActions extends StatelessWidget {
  final int notificationCount;
  final int messageCount;

  const HeaderActions({
    super.key,
    this.notificationCount = 0,
    this.messageCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _buildNotificationButton(context),
        _buildMessageButton(context),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildNotificationButton(BuildContext context) {
    return Stack(
      children: [
        IconButton(
          icon: const Icon(Icons.notifications_outlined),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const NotificationsPage(),
              ),
            );
          },
        ),
        if (notificationCount > 0)
          Positioned(
            right: 8,
            top: 8,
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.circular(6),
              ),
              constraints: const BoxConstraints(
                minWidth: 12,
                minHeight: 12,
              ),
              child: Text(
                notificationCount > 99 ? '99+' : notificationCount.toString(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 8,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildMessageButton(BuildContext context) {
    return Stack(
      children: [
        IconButton(
          icon: const Icon(Icons.message_outlined),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const MessagesPage(),
              ),
            );
          },
        ),
        if (messageCount > 0)
          Positioned(
            right: 8,
            top: 8,
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: Colors.green,
                borderRadius: BorderRadius.circular(6),
              ),
              constraints: const BoxConstraints(
                minWidth: 12,
                minHeight: 12,
              ),
              child: Text(
                messageCount > 99 ? '99+' : messageCount.toString(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 8,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
      ],
    );
  }
}

// Notifications Page
class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        actions: [
          TextButton(
            onPressed: () {
              // Mark all as read
              _markAllAsRead(context);
            },
            child: const Text(
              'Mark all read',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
      body: ListView.builder(
        itemCount: _getNotifications().length,
        itemBuilder: (context, index) {
          final notification = _getNotifications()[index];
          return _buildNotificationTile(context, notification);
        },
      ),
    );
  }

  List<NotificationModel> _getNotifications() {
    // This would typically come from a service or provider
    return [
      NotificationModel(
        id: '1',
        title: 'Job Request Received',
        message: 'Alice Mukamana has applied for your cleaning job',
        time: DateTime.now().subtract(const Duration(hours: 1)),
        isRead: false,
        type: NotificationType.jobRequest,
      ),
      NotificationModel(
        id: '2',
        title: 'Job Completed',
        message: 'Your house cleaning service has been completed',
        time: DateTime.now().subtract(const Duration(hours: 3)),
        isRead: false,
        type: NotificationType.jobComplete,
      ),
      NotificationModel(
        id: '3',
        title: 'Payment Reminder',
        message: 'Payment due for Jean Baptiste\'s childcare service',
        time: DateTime.now().subtract(const Duration(days: 1)),
        isRead: true,
        type: NotificationType.payment,
      ),
    ];
  }

  Widget _buildNotificationTile(BuildContext context, NotificationModel notification) {
    return Container(
      color: notification.isRead ? Colors.white : Colors.blue.shade50,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: _getNotificationColor(notification.type),
          child: Icon(
            _getNotificationIcon(notification.type),
            color: Colors.white,
            size: 20,
          ),
        ),
        title: Text(
          notification.title,
          style: TextStyle(
            fontWeight: notification.isRead ? FontWeight.normal : FontWeight.bold,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(notification.message),
            const SizedBox(height: 4),
            Text(
              _formatTime(notification.time),
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
        trailing: notification.isRead
            ? null
            : Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: Colors.blue,
                  shape: BoxShape.circle,
                ),
              ),
        onTap: () {
          // Mark as read and handle tap
          _handleNotificationTap(context, notification);
        },
      ),
    );
  }

  Color _getNotificationColor(NotificationType type) {
    switch (type) {
      case NotificationType.jobRequest:
        return Colors.blue;
      case NotificationType.jobComplete:
        return Colors.green;
      case NotificationType.payment:
        return Colors.orange;
      case NotificationType.message:
        return Colors.purple;
    }
  }

  IconData _getNotificationIcon(NotificationType type) {
    switch (type) {
      case NotificationType.jobRequest:
        return Icons.work;
      case NotificationType.jobComplete:
        return Icons.check_circle;
      case NotificationType.payment:
        return Icons.payment;
      case NotificationType.message:
        return Icons.message;
    }
  }

  String _formatTime(DateTime time) {
    final now = DateTime.now();
    final difference = now.difference(time);

    if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else {
      return '${difference.inDays}d ago';
    }
  }

  void _markAllAsRead(BuildContext context) {
    // Implement mark all as read functionality
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('All notifications marked as read')),
    );
  }

  void _handleNotificationTap(BuildContext context, NotificationModel notification) {
    // Handle notification tap - navigate to relevant page
    switch (notification.type) {
      case NotificationType.jobRequest:
        // Navigate to job requests page
        break;
      case NotificationType.jobComplete:
        // Navigate to completed jobs page
        break;
      case NotificationType.payment:
        // Navigate to payments page
        break;
      case NotificationType.message:
        // Navigate to messages page
        break;
    }
  }
}

// Messages Page
class MessagesPage extends StatelessWidget {
  const MessagesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Messages'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: ListView.builder(
        itemCount: _getConversations().length,
        itemBuilder: (context, index) {
          final conversation = _getConversations()[index];
          return _buildConversationTile(context, conversation);
        },
      ),
    );
  }

  List<ConversationModel> _getConversations() {
    // This would typically come from a service or provider
    return [
      ConversationModel(
        id: '1',
        name: 'Alice Mukamana',
        lastMessage: 'I\'ll be there at 10 AM tomorrow',
        time: DateTime.now().subtract(const Duration(minutes: 30)),
        unreadCount: 2,
        avatar: null,
        isOnline: true,
      ),
      ConversationModel(
        id: '2',
        name: 'Jean Baptiste',
        lastMessage: 'Thank you for choosing me for childcare',
        time: DateTime.now().subtract(const Duration(hours: 2)),
        unreadCount: 0,
        avatar: null,
        isOnline: false,
      ),
      ConversationModel(
        id: '3',
        name: 'Claire Uwimana',
        lastMessage: 'The cleaning is done. Everything looks great!',
        time: DateTime.now().subtract(const Duration(hours: 5)),
        unreadCount: 1,
        avatar: null,
        isOnline: true,
      ),
    ];
  }

  Widget _buildConversationTile(BuildContext context, ConversationModel conversation) {
    return ListTile(
      leading: Stack(
        children: [
          CircleAvatar(
            radius: 25,
            backgroundColor: Colors.grey.shade300,
            child: conversation.avatar != null
                ? ClipOval(
                    child: Image.network(
                      conversation.avatar!,
                      width: 50,
                      height: 50,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          const Icon(Icons.person),
                    ),
                  )
                : const Icon(Icons.person),
          ),
          if (conversation.isOnline)
            Positioned(
              bottom: 0,
              right: 0,
              child: Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: Colors.green,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
              ),
            ),
        ],
      ),
      title: Text(
        conversation.name,
        style: TextStyle(
          fontWeight: conversation.unreadCount > 0 
              ? FontWeight.bold 
              : FontWeight.normal,
        ),
      ),
      subtitle: Text(
        conversation.lastMessage,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: conversation.unreadCount > 0 
              ? Colors.black87 
              : Colors.grey.shade600,
          fontWeight: conversation.unreadCount > 0 
              ? FontWeight.w500 
              : FontWeight.normal,
        ),
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            _formatTime(conversation.time),
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
            ),
          ),
          if (conversation.unreadCount > 0)
            Container(
              margin: const EdgeInsets.only(top: 4),
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
                borderRadius: BorderRadius.circular(10),
              ),
              constraints: const BoxConstraints(
                minWidth: 20,
                minHeight: 20,
              ),
              child: Text(
                conversation.unreadCount > 9 
                    ? '9+' 
                    : conversation.unreadCount.toString(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ),
        ],
      ),
      onTap: () {
        // Navigate to chat page
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ChatPage(conversation: conversation),
          ),
        );
      },
    );
  }

  String _formatTime(DateTime time) {
    final now = DateTime.now();
    final difference = now.difference(time);

    if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d';
    } else {
      return '${time.day}/${time.month}';
    }
  }
}

// Simple Chat Page
class ChatPage extends StatelessWidget {
  final ConversationModel conversation;

  const ChatPage({super.key, required this.conversation});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: Colors.grey.shade300,
              child: const Icon(Icons.person),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    conversation.name,
                    style: const TextStyle(fontSize: 16),
                  ),
                  if (conversation.isOnline)
                    const Text(
                      'Online',
                      style: TextStyle(fontSize: 12, color: Colors.white70),
                    ),
                ],
              ),
            ),
          ],
        ),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: const Center(
        child: Text('Chat implementation goes here'),
      ),
    );
  }
}

// Data Models
class NotificationModel {
  final String id;
  final String title;
  final String message;
  final DateTime time;
  final bool isRead;
  final NotificationType type;

  NotificationModel({
    required this.id,
    required this.title,
    required this.message,
    required this.time,
    required this.isRead,
    required this.type,
  });
}

class ConversationModel {
  final String id;
  final String name;
  final String lastMessage;
  final DateTime time;
  final int unreadCount;
  final String? avatar;
  final bool isOnline;

  ConversationModel({
    required this.id,
    required this.name,
    required this.lastMessage,
    required this.time,
    required this.unreadCount,
    this.avatar,
    required this.isOnline,
  });
}

enum NotificationType {
  jobRequest,
  jobComplete,
  payment,
  message,
}