import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
// import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:my_chat_app/widegts/new_message_bubble.dart';

class ChatMessage extends StatelessWidget {
  const ChatMessage({super.key});

  @override
  Widget build(BuildContext context) {
    final authenticatedUserId = FirebaseAuth.instance.currentUser!;

    return StreamBuilder(
      stream: FirebaseFirestore.instance
          .collection('chat')
          .orderBy(
            'createdAt',
            descending: true,
          )
          .snapshots(),
      builder: (cxt, chatSnapshot) {
        if (chatSnapshot.connectionState == ConnectionState.waiting) {
          return CircularProgressIndicator();
        }
        if (!chatSnapshot.hasData || chatSnapshot.data!.docs.isEmpty) {
          return Center(child: Text('No messages yet'));
        }
        if (chatSnapshot.hasError) {
          return Center(child: Text('Error: ${chatSnapshot.error}'));
        }

        final loadedMessage = chatSnapshot.data!.docs;

        return ListView.builder(
            padding: const EdgeInsets.only(
              bottom: 30,
              left: 2,
              right: 2,
            ),
            reverse: true,
            itemCount: loadedMessage.length,
            itemBuilder: (cxt, index) {
              final chatMessage = loadedMessage[index].data();

              final time = chatMessage['createdAt'];
              final formattedTime =
                  time.toDate().toLocal().toString().substring(11, 16);

              final nextChatMessage = index + 1 < loadedMessage.length
                  ? loadedMessage[index + 1].data()
                  : null;
              final currentMessageUserId = chatMessage['userId'];
              final nextMessageUserId =
                  nextChatMessage != null ? nextChatMessage['userId'] : null;
              final nextUserIsSame = currentMessageUserId == nextMessageUserId;

              if (nextUserIsSame) {
                return MessageBubble.next(
                    messageTime: formattedTime,
                    message: chatMessage['text'],
                    isMe: authenticatedUserId.uid == currentMessageUserId);
              } else {
                return MessageBubble.first(
                    userImage: null,
                    username: chatMessage['username'],
                    message: chatMessage['text'],
                    isMe: authenticatedUserId.uid == currentMessageUserId,
                    messageTime: formattedTime);
              }
            });
      },
    );
  }
}
