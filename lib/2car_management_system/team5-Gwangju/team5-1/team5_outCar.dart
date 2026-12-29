import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'package:team_husky/2car_management_system/team5-Gwangju/team5-1/team5_outCar_card.dart';

import '../team5_adress.dart';

class Team5Outcar extends StatefulWidget {
  final String name;
  final String email;

  const Team5Outcar({
    super.key,
    required this.name,
    required this.email,
  });

  @override
  State<Team5Outcar> createState() => _OutCarState();
}

class _OutCarState extends State<Team5Outcar> {
  int location = 0;
  String dataAdress = '';
  String movedLocation = '';

  // 오늘 날짜의 차량 리스트 주소
  String get carListAdress => TEAM5CARLIST + formatTodayDate();

  // --------------------------------------------------
  // 1. 픽업 / 취소
  // 기존 카드에 있던 Firebase 업데이트 로직
  // --------------------------------------------------
  Future<void> _updatePickup({
    required String dataId,
    required String name,
  }) async {
    try {
      await FirebaseFirestore.instance
          .collection(TEAM5FIELD)
          .doc(dataId)
          .update({
        'name': name.isEmpty ? widget.name : '',
      });
    } catch (e) {
      print(e);
    }
  }

  // --------------------------------------------------
  // 2. 회차완료
  // 기존 카드에 있던 Firebase 업데이트 로직
  // --------------------------------------------------
  Future<void> _completeReturn({
    required String dataId,
  }) async {
    try {
      await FirebaseFirestore.instance
          .collection(TEAM5FIELD)
          .doc(dataId)
          .update({
        'color': 1,
        'name': '',
      });
    } catch (e) {
      print(e);
    }
  }

  // --------------------------------------------------
  // 3. 출차완료
  // 기존 카드에 있던 삭제 및 업데이트 로직
  // --------------------------------------------------
  Future<void> _completeOut({
    required String dataId,
    required String name,
    required int location,
    required String movedLocation,
    required String option12,
    required String etc,
    required String wigetName,
  }) async {
    // 기존 TEAM5FIELD 문서 삭제
    try {
      await FirebaseFirestore.instance
          .collection(TEAM5FIELD)
          .doc(dataId)
          .delete();

      print('문서 삭제 완료');
    } catch (e) {
      print('문서 삭제 오류: $e');
    }

    // 기존 TEAM5CARLIST 출차 정보 업데이트
    try {
      await FirebaseFirestore.instance
          .collection(carListAdress)
          .doc(dataId)
          .update({
        'out': FieldValue.serverTimestamp(),
        'outName': name,
        'outLocation': location,
        'movedLocation': movedLocation,
        'etc': '$option12 $etc',
        'wigetName': wigetName,
      });

      print('출차완료 업데이트 완료');
    } catch (e) {
      print('데이터가없어 업데이트가 존재하지 않습니다');

      if (!mounted) return;

      showDialog(
        context: context,
        builder: (BuildContext dialogContext) {
          return AlertDialog(
            title: const Text('하루 지난 데이터 입니다 '),
            actions: [
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(dialogContext);
                },
                child: const Text('확인'),
              ),
            ],
          );
        },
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

        final docs = snapshot.data!.docs;

        final filteredDocs = docs
            .where((doc) =>
        doc['color'] == 2 || doc['color'] == 4)
            .toList();

        // 데이터 없으면 나오는 문구
        if (filteredDocs.isEmpty) {
          return Container(
            width: double.infinity,
            margin: const EdgeInsets.symmetric(horizontal: 10),
            padding: const EdgeInsets.symmetric(
              horizontal: 22,
              vertical: 24,
            ),
            decoration: BoxDecoration(
              color: const Color(0xFF111111),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: const Color(0xFF333333),
                width: 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'FLOOR GUIDE',
                  style: TextStyle(
                    color: Color(0xFFB8B8B8),
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 3,
                  ),
                ),

                const SizedBox(height: 8),

                Container(
                  height: 1,
                  color: const Color(0xFF444444),
                ),

                const SizedBox(height: 8),

                _floorItem(
                  floor: '7F',
                  title: '오너스 라운지',
                  subtitle: '루프탑 카페',
                ),

                _floorItem(
                  floor: '6F',
                  title: '특별한 전시공간',
                  subtitle: 'GV90 신차 등',
                ),

                _floorItem(
                  floor: '5F',
                  title: 'EV 전동화 모델',
                  subtitle: '전시공간',
                ),

                _floorItem(
                  floor: '4F',
                  title: '세단 전시공간',
                  subtitle: 'CMF 브랜드 큐브',
                ),

                _floorItem(
                  floor: '3F',
                  title: 'SUV 전시공간',
                  subtitle: '컬렉션 라운지 (상품)',
                ),

                _floorItem(
                  floor: '2F',
                  title: '시승 라운지',
                  subtitle: '시승 전후 대기공간',
                  isLast: true,
                ),
              ],
            ),
          );
        }

        // 데이터 있으면 기존 출차모드
        return ListView.builder(
          padding: EdgeInsets.zero,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: filteredDocs.length,
          itemBuilder: (context, index) {
            final doc = filteredDocs[index];
            final data = doc.data();

            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10.0),
              child: Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Team5OutcarCard(
                  carNumber: data['carNumber'],
                  name: data['name'],
                  option12: data['option12'],
                  etc: data['etc'],
                  dataId: doc.id,
                  location: data['location'],
                  myName: widget.name,
                  dataAdress: TEAM5CARLIST,
                  movedLocation: data['movedLocation'],
                  wigetName: data['wigetName'],
                  color: data['color'],
                  choolchaNum: index + 1,
                  email: widget.email,

                  // 픽업 / 취소
                  onPickup: () => _updatePickup(
                    dataId: doc.id,
                    name: data['name'],
                  ),

                  // 회차완료
                  onReturn: () => _completeReturn(
                    dataId: doc.id,
                  ),

                  // 출차완료
                  onOut: () => _completeOut(
                    dataId: doc.id,
                    name: data['name'],
                    location: data['location'],
                    movedLocation: data['movedLocation'],
                    option12: data['option12'],
                    etc: data['etc'],
                    wigetName: data['wigetName'],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  // --------------------------------------------------
  // 기존 층별 안내 UI
  // --------------------------------------------------
  Widget _floorItem({
    required String floor,
    required String title,
    required String subtitle,
    bool isLast = false,
  }) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 15),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(
                width: 48,
                child: Text(
                  floor,
                  style: const TextStyle(
                    color: Color(0xFFC6A667),
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                  ),
                ),
              ),

              const SizedBox(width: 14),

              Expanded(
                child: Row(
                  children: [
                    Flexible(
                      child: Text(
                        title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),

                    const SizedBox(width: 8),

                    Expanded(
                      child: Text(
                        subtitle,
                        style: const TextStyle(
                          color: Color(0xFFAAAAAA),
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        if (!isLast)
          Container(
            height: 1,
            color: const Color(0xFF292929),
          ),
      ],
    );
  }
}