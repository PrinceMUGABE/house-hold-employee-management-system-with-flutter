import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/chat_modal.dart';

class ChatService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Get chat messages stream
  Stream<List<ChatMessage>> getMessages(String hireRequestId) {
    return _firestore
        .collection('hire_requests')
        .doc(hireRequestId)
        .collection('messages')
        .orderBy('timestamp', descending: false)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            return ChatMessage(
              id: doc.id,
              senderId: doc['senderId'],
              senderName: doc['senderName'],
              message: doc['message'],
              timestamp: (doc['timestamp'] as Timestamp).toDate(),
              isFromHelper: doc['isFromHelper'],
              attachmentUrl: doc['attachmentUrl'],
              attachmentType: doc['attachmentType'],
            );
          }).toList();
        });
  }

  // Send a message
  Future<void> sendMessage({
    required String hireRequestId,
    required String message,
    required bool isFromHelper,
    String? attachmentUrl,
    String? attachmentType,
  }) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('User not logged in');

    await _firestore
        .collection('hire_requests')
        .doc(hireRequestId)
        .collection('messages')
        .add({
          'senderId': user.uid,
          'senderName': isFromHelper ? 'Helper' : 'You',
          'message': message,
          'timestamp': FieldValue.serverTimestamp(),
          'isFromHelper': isFromHelper,
          'attachmentUrl': attachmentUrl,
          'attachmentType': attachmentType,
        });

    // Update last message timestamp in hire request
    await _firestore.collection('hire_requests').doc(hireRequestId).update({
      'lastMessageAt': FieldValue.serverTimestamp(),
    });
  }

  // Mark messages as read
  Future<void> markMessagesAsRead(String hireRequestId) async {
    final user = _auth.currentUser;
    if (user == null) return;

    // Get all unread messages from the other user
    final messages = await _firestore
        .collection('hire_requests')
        .doc(hireRequestId)
        .collection('messages')
        .where('senderId', isNotEqualTo: user.uid)
        .where('isRead', isEqualTo: false)
        .get();

    // Batch update
    final batch = _firestore.batch();
    for (final doc in messages.docs) {
      batch.update(doc.reference, {'isRead': true});
    }
    await batch.commit();
  }

  // Get last message for each hire request
  Stream<ChatMessage?> getLastMessage(String hireRequestId) {
    return _firestore
        .collection('hire_requests')
        .doc(hireRequestId)
        .collection('messages')
        .orderBy('timestamp', descending: true)
        .limit(1)
        .snapshots()
        .map((snapshot) {
          if (snapshot.docs.isNotEmpty) {
            final doc = snapshot.docs.first;
            return ChatMessage(
              id: doc.id,
              senderId: doc['senderId'],
              senderName: doc['senderName'],
              message: doc['message'],
              timestamp: (doc['timestamp'] as Timestamp).toDate(),
              isFromHelper: doc['isFromHelper'],
              attachmentUrl: doc['attachmentUrl'],
              attachmentType: doc['attachmentType'],
            );
          }
          return null;
        });
  }

  // Get unread message count for a hire request
  Stream<int> getUnreadMessageCount(String hireRequestId, String userId) {
    return _firestore
        .collection('hire_requests')
        .doc(hireRequestId)
        .collection('messages')
        .where('senderId', isNotEqualTo: userId)
        .where('isRead', isEqualTo: false)
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }


  // Add to your ChatService class
Stream<int> getTotalUnreadMessagesCount(String userId) {
  return _firestore
      .collection('hire_requests')
      .where('helperUid', isEqualTo: userId)
      .snapshots()
      .asyncMap((querySnapshot) async {
    int totalUnread = 0;
    for (var doc in querySnapshot.docs) {
      final unread = await _firestore
          .collection('hire_requests')
          .doc(doc.id)
          .collection('messages')
          .where('senderId', isNotEqualTo: userId)
          .where('isRead', isEqualTo: false)
          .get()
          .then((snapshot) => snapshot.docs.length);
      totalUnread += unread;
    }
    return totalUnread;
  });
}
}
