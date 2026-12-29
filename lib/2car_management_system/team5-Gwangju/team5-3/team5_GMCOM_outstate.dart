import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../team5_adress.dart';
import 'team5_gmcom_outstate_card.dart';

class Team5GmcomOutstate extends StatefulWidget {
  const Team5GmcomOutstate({super.key});

  @override
  State<Team5GmcomOutstate> createState() => _Team5GmcomOutstateState();
}

class _Team5GmcomOutstateState extends State<Team5GmcomOutstate> {

  // 선택된 차량 문서 ID
  String? selectedCarId;

  // 취소중인 차량 문서 ID 여러 개 관리
  final Set<String> cancelingCarIds = {};

  // 현재 메시지 전송 중인 차량 ID
  final Set<String> sendingCarIds = {};

  // 출차취소 메시지 전송
  Future<void> _sendCancelMessage({
    required String carNumber,
    required String documentId,
  }) async {

    // 이미 취소중이거나 전송 중이면 중복 실행 방지
    if (cancelingCarIds.contains(documentId) ||
        sendingCarIds.contains(documentId)) {
      return;
    }

    setState(() {
      sendingCarIds.add(documentId);
    });

    try {
      // Firestore 메시지 전송
      await FirebaseFirestore.instance.doc(MESSAGE1).set({
        'message': '$carNumber 출차취소 요청드립니다!',
        'createdAt': FieldValue.serverTimestamp(),
        'messageId': DateTime.now().microsecondsSinceEpoch.toString(),
        'from': '지엠컴',
      });

      if (!mounted) return;

      // 전송 성공한 차량만 취소중 처리
      setState(() {
        sendingCarIds.remove(documentId);
        cancelingCarIds.add(documentId);
        selectedCarId = null;
      });

      // 전송 완료 안내
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('취소요청 메시지 전송.'),
        ),
      );

    } catch (e) {
      if (!mounted) return;

      setState(() {
        sendingCarIds.remove(documentId);
      });

      // 전송 실패 안내
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('취소요청 메시지 전송 실패: $e'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: FirebaseFirestore.instance
          .collection(TEAM5FIELD)
          .orderBy('option10')
          .snapshots(),

      builder: (
          BuildContext context,
          AsyncSnapshot<QuerySnapshot<Map<String, dynamic>>> snapshot,
          ) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (snapshot.hasError) {
          return const SizedBox.shrink();
        }

        final docs = snapshot.data?.docs ?? [];

        // 현재 Firestore 문서 ID로 데이터 조회
        final docsMap = {
          for (final doc in docs) doc.id: doc,
        };

        // color가 2 또는 4가 아니면 취소 상태 초기화
        cancelingCarIds.removeWhere((id) {
          final doc = docsMap[id];

          if (doc == null) return true;

          final color = doc.data()['color'];

          return color != 2 && color != 4;
        });

        // 출차 대상 데이터만 필터링
        final filteredDocs = docs
            .where((doc) =>
        doc['color'] == 2 || doc['color'] == 4)
            .toList();

        // 1. color가 1, 2, 4인 데이터
        final color124 = docs
            .where((doc) =>
        doc['color'] == 1 ||
            doc['color'] == 2 ||
            doc['color'] == 4)
            .toList();

        // 2. color가 3인 데이터
        final color3 = docs
            .where((doc) => doc['color'] == 3)
            .toList();

        // 출차 대상 데이터가 없으면 안내 텍스트 표시
        if (filteredDocs.isEmpty) {
          return Center(
            child: Column(
              children: [
                Text(
                  '발렛차량',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  '${color124.length}대',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 30),
                Text(
                  '자가주차',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '(직원,행사,작업 포함)',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  '${color3.length}대',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          );
        }

        // 데이터가 있으면 기존 4열 Grid 표시
        return LayoutBuilder(
          builder: (context, constraints) {
            const int columns = 4;
            const double spacing = 8;

            final double cardWidth =
                (constraints.maxWidth - spacing * (columns - 1)) /
                    columns;

            final double cardHeight = cardWidth * 1.25;

            return GridView.builder(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 8,
              ),
              shrinkWrap: false,
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: filteredDocs.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns,
                crossAxisSpacing: spacing,
                mainAxisSpacing: spacing,
                mainAxisExtent: cardHeight,
              ),
              itemBuilder: (context, index) {
                final doc = filteredDocs[index];
                final data = doc.data();

                final bool isSelected = selectedCarId == doc.id;

                final bool isCanceling =
                cancelingCarIds.contains(doc.id);

                final bool isSending =
                sendingCarIds.contains(doc.id);

                return GestureDetector(
                  onTap: () {
                    if (isCanceling || isSending) return;

                    setState(() {
                      selectedCarId =
                      isSelected ? null : doc.id;
                    });
                  },
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [

                      // 기존 차량 카드
                      Positioned.fill(
                        child: Team5GmcomOutstateCard(
                          carNumber: data['carNumber'] ?? '',
                          brand: data['carBrand'] ?? '',
                          model: data['carModel'] ?? '',
                          name: data['name'] ?? '',
                          color: data['color'] ?? 1,
                        ),
                      ),

                      // 취소중일 때 회색 배경 표시
                      if (isCanceling)
                        Positioned.fill(
                          child: Container(
                            decoration: BoxDecoration(
                              color: const Color(0xFF78909C)
                                  .withOpacity(0.9),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Center(
                              child: Text(
                                '취소중',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),

                      // 메시지 전송 중 표시
                      if (isSending)
                        Positioned.fill(
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.65),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Center(
                              child: CircularProgressIndicator(
                                color: Color(0xFFFFC107),
                              ),
                            ),
                          ),
                        ),

                      // 선택된 카드에만 버튼 표시
                      if (isSelected &&
                          !isCanceling &&
                          !isSending)
                        Positioned(
                          top: 100,
                          right: 10,
                          child: SizedBox(
                            width: cardWidth * 0.7,
                            height: cardHeight * 0.3,
                            child: ElevatedButton(
                              onPressed: () {
                                _sendCancelMessage(
                                  carNumber: data['carNumber'] ?? '',
                                  documentId: doc.id,
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor:
                                const Color(0xFFFFC107),
                                foregroundColor:
                                const Color(0xFF17233C),
                                elevation: 4,
                                shadowColor:
                                const Color(0xFFFFC107)
                                    .withOpacity(0.35),
                                padding: EdgeInsets.zero,
                                minimumSize: Size.zero,
                                tapTargetSize:
                                MaterialTapTargetSize.shrinkWrap,
                                shape: RoundedRectangleBorder(
                                  borderRadius:
                                  BorderRadius.circular(6),
                                  side: const BorderSide(
                                    color: Color(0xFFE6D19A),
                                    width: 1,
                                  ),
                                ),
                              ),
                              child: const FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  '출차취소',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}