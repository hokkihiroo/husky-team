import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:team_husky/2car_management_system/team5-Gwangju/team5-1/team5_carList.dart';
import 'package:team_husky/2car_management_system/team5-Gwangju/team5-3/team5_GMCOM_outstate.dart';
import 'package:team_husky/2car_management_system/team5-Gwangju/team5-3/team5_GMCOM_search.dart';
import 'package:team_husky/2car_management_system/team5-Gwangju/team5-3/team5_message.dart';

import '../team5_adress.dart';

class Team5GmcomMain extends StatefulWidget {
  final String email;

  const Team5GmcomMain({
    super.key,
    required this.email,
  });

  @override
  State<Team5GmcomMain> createState() => _Team5GmcomMainState();
}

class _Team5GmcomMainState extends State<Team5GmcomMain> {
/////////////////////////////////////////////////////////////////
  // 확인했습니다 자동 답변 전송
  Future<void> _sendConfirmMessage() async {
    try {
      await FirebaseFirestore.instance.doc(MESSAGE1).set({
        'message': '넵 확인했습니다!',
        'createdAt': FieldValue.serverTimestamp(),
        'messageId': DateTime.now().microsecondsSinceEpoch.toString(),
        'from': '지엠컴',
      });

      debugPrint('확인했습니다. 답변 전송 완료');
    } catch (e) {
      debugPrint('답변 전송 실패: $e');
    }
  }
  ////////////////////////////////////////////////////////////////
  // 메시지 수신 다이얼로그
  void _showReceivedMessage(String message) {
    if (!mounted) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: const Color(0xFF222222),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: Row(
            children: [
              const Icon(
                Icons.mail_outline_rounded,
                color: Color(0xFFFFC107),
                size: 28,
              ),
              const SizedBox(width: 10),
              const Text(
                '새로운 메시지',
                style: TextStyle(
                  color: Color(0xFFFFC107),
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              const Spacer(),
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext);
                  _showMessageDialog();

                },
                child: const Text(
                  '직접답변',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
          content: Text(
            message,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // 확인답변하기
                  SizedBox(
                    height: 38,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFFC107),
                        foregroundColor: Colors.black,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      onPressed: () async {
                        Navigator.pop(dialogContext);

                        await _sendConfirmMessage();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('확인답변 전송완료.'),
                          ),
                        );
                      },
                      child: const Text(
                        '확인답변하기',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 20,
                  ),
                  // 직접답변하기
                  SizedBox(
                    height: 38,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF333333),
                        foregroundColor: const Color(0xFFFFC107),
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        side: const BorderSide(
                          color: Color(0xFFFFC107),
                          width: 1,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      onPressed: () {
                        Navigator.pop(dialogContext);
                      },
                      child: const Text(
                        '닫기',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }





  @override
  void initState() {
    super.initState();

    // 지정된 이메일 계정만 메시지 감지 구독
    if (widget.email == 'gj1@teamhusky.co.kr') {
      _listenMessage();
    }
  }
  // 메시지 실시간 감지 구독
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>?
  messageSubscription;

  // 마지막으로 확인한 메시지 시간
  DateTime? lastMessageTime;

  // 마지막으로 확인한 메시지 ID
  String? lastMessageId;

// Firestore 메시지 실시간 감지
  void _listenMessage() {
    messageSubscription = FirebaseFirestore.instance
        .doc(MESSAGE2)
        .snapshots()
        .listen((snapshot) {

      if (!snapshot.exists) return;

      final data = snapshot.data();

      if (data == null) return;

      final message = data['message'] ?? '';
      final messageId = data['messageId'] ?? '';

      if (message.toString().isEmpty ||
          messageId.toString().isEmpty) {
        return;
      }

      // 최초 데이터는 기존 메시지이므로 표시하지 않음
      if (lastMessageId == null) {
        lastMessageId = messageId.toString();

        debugPrint('최초 메시지 확인: $message');

        return;
      }

      // 새로운 메시지 감지
      if (messageId.toString() != lastMessageId) {
        lastMessageId = messageId.toString();

        debugPrint('새로운 메시지 도착!');
        debugPrint('메시지 내용: $message');

        // 다이얼로그 표시
        if (mounted) {

          SystemSound.play(SystemSoundType.alert);
          _showReceivedMessage(message.toString());
        }
      }
    },
        onError: (error) {
          debugPrint('메시지 감지 오류: $error');
        });
  }

  @override
  void dispose() {
    // 화면을 나가면 실시간 감지 종료
    messageSubscription?.cancel();

    super.dispose();
  }

  void _showMessageDialog() {
    if (widget.email != 'gj1@teamhusky.co.kr') {
      showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            backgroundColor: const Color(0xFF222222),
            title: const Text(
              '안내',
              style: TextStyle(
                color: Color(0xFFFFC107),
                fontWeight: FontWeight.bold,
              ),
            ),
            content: const Text(
              '지엠컴 내부에서만 \n보낼 수 있습니다.',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text(
                  '확인',
                  style: TextStyle(
                    color: Color(0xFFFFC107),
                  ),
                ),
              ),
            ],
          );
        },
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) {
        return const Team5Message();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Colors.yellow,
            size: 21,
          ),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: const Text(
          '제네시스광주 지엠컴전용 출차요청 시스템',
          style: TextStyle(
            color: Colors.white,
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),
        ),
        titleSpacing: 0,
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          const int columns = 4;
          const double spacing = 8;

          final double cardWidth =
              (constraints.maxWidth - spacing * (columns - 1)) / columns;

          final double cardHeight = cardWidth * 1.25;

          final double listHeight = (cardHeight * 2) + spacing + 20;

          return Stack(
            children: [
              Align(
                alignment: Alignment.topCenter,
                child: SizedBox(
                  height: listHeight,
                  width: double.infinity,
                  child: const Team5GmcomOutstate(),
                ),
              ),

              Align(
                alignment: const Alignment(0, 0.1),
                child: Team5GmcomSearch(
                  width: constraints.maxWidth * 0.65,
                ),
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: bottomOne(),
    );
  }

  Widget bottomOne() {
    return BottomAppBar(
      color: Colors.black,
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          vertical: 8,
        ),
        child: Row(
          children: [
            const SizedBox(width: 8),

            Expanded(
              flex: 3,
              child: SizedBox(
                height: 70,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFFC107),
                    foregroundColor: Colors.black,
                    elevation: 5,
                    shadowColor: const Color(0xFFFFC107).withOpacity(0.3),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    textStyle: const TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 25,
                      letterSpacing: 2,
                    ),
                  ),
                  onPressed: () {
                    _showMessageDialog();
                  },
                  child: const Text('Message'),
                ),
              ),
            ),

            const SizedBox(width: 10),

            Expanded(
              flex: 1,
              child: SizedBox(
                height: 70,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF252525),
                    foregroundColor: const Color(0xFFFFC107),
                    elevation: 3,
                    side: const BorderSide(
                      color: Color(0xFFFFC107),
                      width: 1.2,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => Team5CarList(),
                      ),
                    );
                  },
                  child: const Icon(
                    Icons.description_outlined,
                    size: 30,
                  ),
                ),
              ),
            ),

            const SizedBox(width: 8),
          ],
        ),
      ),
    );
  }
}