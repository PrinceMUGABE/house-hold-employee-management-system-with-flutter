import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:employement_management_app/models/hire_request.dart';
import 'package:employement_management_app/services/hire_request_services.dart';
import 'package:employement_management_app/services/chat_service.dart';
import 'package:employement_management_app/models/chat_modal.dart';
import 'package:intl/intl.dart';
import '../auth_service.dart';

class HouseHolderMessagesPage extends StatefulWidget {
  const HouseHolderMessagesPage({super.key});

  @override
  State<HouseHolderMessagesPage> createState() => _HouseHolderMessagesPageState();
}

class _HouseHolderMessagesPageState extends State<HouseHolderMessagesPage> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hireRequestService = Provider.of<HireRequestService>(context);
    final chatService = Provider.of<ChatService>(context);
    final currentUser = Provider.of<AuthService>(context).currentUser;

    if (currentUser == null) {
      return const Center(child: Text('Please log in to view messages'));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Messages'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              showSearch(
                context: context,
                delegate: MessagesSearchDelegate(
                  hireRequestService: hireRequestService,
                  employerUid: currentUser.uid,
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search messages...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onChanged: (value) {
                setState(() {});
              },
            ),
          ),
          Expanded(
            child: StreamBuilder<List<HireRequest>>(
              stream: hireRequestService.streamHireRequestsByEmployer(currentUser.uid),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }

                final requests = snapshot.data ?? [];
                if (requests.isEmpty) {
                  return const Center(child: Text('No active requests found'));
                }

                // Filter requests based on search term
                final filteredRequests = requests.where((request) {
                  final searchTerm = _searchController.text.toLowerCase();
                  return request.helperName.toLowerCase().contains(searchTerm) ||
                      request.workAddress.toLowerCase().contains(searchTerm) ||
                      request.activities.join(', ').toLowerCase().contains(searchTerm);
                }).toList();

                return ListView.builder(
                  itemCount: filteredRequests.length,
                  itemBuilder: (context, index) {
                    final request = filteredRequests[index];
                    return _buildRequestMessageCard(request, chatService);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRequestMessageCard(HireRequest request, ChatService chatService) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ChatDetailPage(
                hireRequestId: request.id,
                helperName: request.helperName,
                isHouseHolder: true, // Added to distinguish house holder view
              ),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    request.helperName,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: _getStatusColor(request.status).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: _getStatusColor(request.status).withOpacity(0.3),
                      ),
                    ),
                    child: Text(
                      request.statusDisplayText,
                      style: TextStyle(
                        color: _getStatusColor(request.status),
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                request.activities.join(', '),
                style: TextStyle(color: Colors.grey.shade600),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.calendar_today, size: 16, color: Colors.grey.shade600),
                  const SizedBox(width: 4),
                  Text(
                    '${DateFormat('MMM d').format(request.startDate)} - ${DateFormat('MMM d').format(request.endDate)}',
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                  ),
                  const SizedBox(width: 16),
                  Icon(Icons.access_time, size: 16, color: Colors.grey.shade600),
                  const SizedBox(width: 4),
                  Text(
                    '${request.startTime} (${request.hoursPerDay} hrs)',
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              StreamBuilder<List<ChatMessage>>(
                stream: chatService.getMessages(request.id),
                builder: (context, snapshot) {
                  if (snapshot.hasData && snapshot.data!.isNotEmpty) {
                    final lastMessage = snapshot.data!.last;
                    return Row(
                      children: [
                        Expanded(
                          child: Text(
                            lastMessage.message,
                            style: const TextStyle(fontSize: 14),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Text(
                          DateFormat('h:mm a').format(lastMessage.timestamp),
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    );
                  }
                  return const Text(
                    'No messages yet',
                    style: TextStyle(color: Colors.grey),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getStatusColor(HireStatus status) {
    switch (status) {
      case HireStatus.pending:
        return Colors.orange;
      case HireStatus.ongoing:
        return Colors.blue;
      case HireStatus.finished:
        return Colors.green;
      case HireStatus.canceled:
        return Colors.red;
    }
  }
}

// Update the ChatDetailPage to handle both house holder and helper views
class ChatDetailPage extends StatefulWidget {
  final String hireRequestId;
  final String helperName;
  final bool isHouseHolder;

  const ChatDetailPage({
    super.key,
    required this.hireRequestId,
    required this.helperName,
    this.isHouseHolder = false,
  });

  @override
  State<ChatDetailPage> createState() => _ChatDetailPageState();
}

class _ChatDetailPageState extends State<ChatDetailPage> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final chatService = Provider.of<ChatService>(context);
    final currentUser = Provider.of<AuthService>(context).currentUser;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.helperName),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () {
              // Show request details
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<List<ChatMessage>>(
              stream: chatService.getMessages(widget.hireRequestId),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }

                final messages = snapshot.data ?? [];

                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (_scrollController.hasClients) {
                    _scrollController.animateTo(
                      _scrollController.position.maxScrollExtent,
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeOut,
                    );
                  }
                });

                return ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(8),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final message = messages[index];
                    return _buildMessageBubble(
                      message,
                      isMe: message.senderId == currentUser?.uid,
                    );
                  },
                );
              },
            ),
          ),
          _buildMessageInput(chatService),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessage message, {required bool isMe}) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isMe
              ? Theme.of(context).colorScheme.primary
              : Colors.grey.shade200,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(12),
            topRight: const Radius.circular(12),
            bottomLeft: isMe
                ? const Radius.circular(12)
                : const Radius.circular(0),
            bottomRight: isMe
                ? const Radius.circular(0)
                : const Radius.circular(12),
          ),
        ),
        child: Column(
          crossAxisAlignment:
              isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            if (!isMe)
              Text(
                message.senderName,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            if (message.attachmentUrl != null)
              _buildAttachment(message),
            Text(
              message.message,
              style: TextStyle(
                color: isMe ? Colors.white : Colors.black,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              DateFormat('h:mm a').format(message.timestamp),
              style: TextStyle(
                color: isMe ? Colors.white70 : Colors.grey.shade600,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAttachment(ChatMessage message) {
    if (message.attachmentType == 'image') {
      return Container(
        margin: const EdgeInsets.only(bottom: 8),
        child: Image.network(
          message.attachmentUrl!,
          width: 200,
          height: 200,
          fit: BoxFit.cover,
        ),
      );
    } else {
      return Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            const Icon(Icons.insert_drive_file),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Attachment: ${message.attachmentType}',
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      );
    }
  }

  Widget _buildMessageInput(ChatService chatService) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        border: Border(top: BorderSide(color: Colors.grey.shade300)),
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.attach_file),
            onPressed: () {
              // Handle attachment
            },
          ),
          Expanded(
            child: TextField(
              controller: _messageController,
              decoration: const InputDecoration(
                hintText: 'Type a message...',
                border: InputBorder.none,
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.send),
            onPressed: () {
              if (_messageController.text.trim().isNotEmpty) {
                chatService.sendMessage(
                  hireRequestId: widget.hireRequestId,
                  message: _messageController.text,
                  isFromHelper: !widget.isHouseHolder, // Set based on user type
                );
                _messageController.clear();
              }
            },
          ),
        ],
      ),
    );
  }
}

class MessagesSearchDelegate extends SearchDelegate {
  final HireRequestService hireRequestService;
  final String employerUid;

  MessagesSearchDelegate({
    required this.hireRequestService,
    required this.employerUid,
  });

  @override
  List<Widget> buildActions(BuildContext context) {
    return [
      IconButton(
        icon: const Icon(Icons.clear),
        onPressed: () {
          query = '';
        },
      ),
    ];
  }

  @override
  Widget buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () {
        close(context, null);
      },
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    return FutureBuilder<List<HireRequest>>(
      future: hireRequestService.getHireRequestsByEmployer(employerUid),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        final requests = snapshot.data ?? [];
        final results = requests.where((request) {
          return request.helperName.toLowerCase().contains(query.toLowerCase()) ||
              request.workAddress.toLowerCase().contains(query.toLowerCase()) ||
              request.activities.join(', ').toLowerCase().contains(query.toLowerCase());
        }).toList();

        return ListView.builder(
          itemCount: results.length,
          itemBuilder: (context, index) {
            final request = results[index];
            return ListTile(
              title: Text(request.helperName),
              subtitle: Text(request.activities.join(', ')),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ChatDetailPage(
                      hireRequestId: request.id,
                      helperName: request.helperName,
                      isHouseHolder: true,
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    return buildResults(context);
  }
}