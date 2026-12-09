import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../team5_adress.dart';

class Team5_1Message extends StatefulWidget {
  const Team5_1Message({super.key});

  @override
  State<Team5_1Message> createState() => _Team5MessageState();
}

class _Team5MessageState extends State<Team5_1Message> {
  // 메시지 입력 컨트롤러
  final TextEditingController messageController =
  TextEditingController();

  // 전송 중복 방지
  bool isSending = false;

  @override
  void dispose() {
    messageController.dispose();
    super.dispose();
  }

  // 메시지 전송
  Future<void> sendMessage() async {
    final message = messageController.text.trim();

    if (message.isEmpty || isSending) return;

    setState(() {
      isSending = true;
    });

    try {
      await FirebaseFirestore.instance.doc(MESSAGE2).set({
        'message': message,
        'createdAt': FieldValue.serverTimestamp(),
        'messageId': DateTime.now().microsecondsSinceEpoch.toString(),
        'from':'팀허스키',
      });

      if (!mounted) return;

      Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('메시지를 전송했습니다.'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isSending = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('메시지 전송 실패: $e'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color(0xFF222222),
      scrollable: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),

      // 제목
      title: const Text(
        '메시지 보내기',
        style: TextStyle(
          color: Color(0xFFFFC107),
          fontWeight: FontWeight.bold,
        ),
      ),

      // 입력창
      content: TextField(
        controller: messageController,
        maxLines: 4,
        maxLength: 40,
        style: const TextStyle(
          color: Colors.white,
        ),
        decoration: InputDecoration(
          hintText: '메시지를 입력하세요.',
          hintStyle: const TextStyle(
            color: Colors.white54,
          ),
          counterStyle: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
          filled: true,
          fillColor: Colors.black,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),

      // 하단 버튼
      actions: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            TextButton(
              onPressed: isSending
                  ? null
                  : () {
                Navigator.pop(context);
              },
              child: const Text(
                '취소',
                style: TextStyle(
                  color: Colors.white70,
                ),
              ),
            ),

            ElevatedButton(
              onPressed: isSending ? null : sendMessage,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFFC107),
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 10,
                ),
              ),
              child: Text(
                isSending ? '전송 중...' : '보내기',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}