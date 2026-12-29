import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:team_husky/2car_management_system/team5-Gwangju/team5-1/team5_electric_card.dart';

import '../team5_adress.dart';

class Team5Electric2 extends StatefulWidget {
  const Team5Electric2({super.key});

  @override
  State<Team5Electric2> createState() => _Team5Electric2State();
}

class _Team5Electric2State extends State<Team5Electric2> {
  DateTime selectedDate = DateTime.now();

  // 어제로 이동
  void _previousDay() {
    setState(() {
      selectedDate = selectedDate.subtract(
        const Duration(days: 1),
      );
    });
  }

  // 다음 날로 이동
  void _nextDay() {
    final today = DateTime.now();

    final nextDay = selectedDate.add(
      const Duration(days: 1),
    );

    if (nextDay.year > today.year ||
        (nextDay.year == today.year && nextDay.month > today.month) ||
        (nextDay.year == today.year &&
            nextDay.month == today.month &&
            nextDay.day > today.day)) {
      return;
    }

    setState(() {
      selectedDate = nextDay;
    });
  }

  // 일별 전기차 충전 리스트 텍스트 만들기
  Future<String> createClipboardTextDaily(DateTime selectedDate) async {
    // 선택한 날짜의 월별 컬렉션 주소
    final String address = '${selectedDate.year}'
        '${selectedDate.month.toString().padLeft(2, '0')}';

    // 선택한 날짜의 시작 시간
    final DateTime startDate = DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day,
    );

    // 다음 날 시작 시간
    final DateTime endDate = startDate.add(
      const Duration(days: 1),
    );

    // 해당 날짜의 데이터만 조회
    final query = await FirebaseFirestore.instance
        .collection(ELECTRICLIST + address)
        .where(
          'enter',
          isGreaterThanOrEqualTo: Timestamp.fromDate(startDate),
        )
        .where(
          'enter',
          isLessThan: Timestamp.fromDate(endDate),
        )
        .orderBy('enter')
        .get();

    final count = query.docs.length;

    final buffer = StringBuffer();

    buffer.writeln(
      '${selectedDate.year}년 '
      '${selectedDate.month}월 '
      '${selectedDate.day}일 전기차 충전리스트',
    );

    buffer.writeln('-------------------총 $count대');

    // 장소 이름 변환
    String getLocationText(int location) {
      switch (location) {
        case 1:
          return '차량내';
        case 2:
          return '거점내';
        case 3:
          return '기타';
        default:
          return '-';
      }
    }

    for (int i = 0; i < count; i++) {
      final doc = query.docs[i];

      final theDay = doc['theDay'];
      final chargeNumber = doc['chargeNumber'];
      final carModel = doc['carModel'];

      final enter = getInTime(doc['enter']);

      final out = doc['out'] is Timestamp
          ? getOutTime((doc['out'] as Timestamp).toDate())
          : '---';

      final selectedLocation = getLocationText(doc['selectedLocation']);

      buffer.writeln(
        '$theDay $chargeNumber $carModel '
        '$enter $out $selectedLocation',
      );
    }

    return buffer.toString();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text(
          '전기충전 일별관리',
          style: TextStyle(
            color: Colors.white,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.copy),
            onPressed: () async {
              final text = await createClipboardTextDaily(selectedDate);

              await Clipboard.setData(
                ClipboardData(text: text),
              );

              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('일별 충전 리스트가 복사되었습니다!'),
                ),
              );
            },
          )
        ],
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(
          color: Colors.white,
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _DateControl(
              onPressLeft: _previousDay,
              onPressRight: _nextDay,
              selectedDate: selectedDate,
            ),

            const _ListState(),

            // [수정] 월별 컬렉션에서 선택한 날짜의 데이터만 조회
            ListModel(
              selectedDate: selectedDate,
            ),
          ],
        ),
      ),
    );
  }
}

class _DateControl extends StatelessWidget {
  final VoidCallback onPressLeft;
  final VoidCallback onPressRight;
  final DateTime selectedDate;

  const _DateControl({
    super.key,
    required this.onPressLeft,
    required this.onPressRight,
    required this.selectedDate,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // 이전 날짜
        IconButton(
          icon: const Icon(
            Icons.chevron_left_outlined,
            color: Colors.white,
          ),
          onPressed: onPressLeft,
        ),

        // 선택된 날짜
        Text(
          "${selectedDate.toLocal()}".split(' ')[0],
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
          ),
        ),

        const SizedBox(width: 2),

        // 요일
        Text(
          team5GetWeeks(selectedDate.weekday),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
          ),
        ),

        // 다음 날짜
        IconButton(
          icon: const Icon(
            Icons.chevron_right_outlined,
            color: Colors.white,
          ),
          onPressed: onPressRight,
        ),
      ],
    );
  }
}

class _ListState extends StatelessWidget {
  const _ListState({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15.0),
      child: Container(
        height: 40,
        color: Colors.grey.shade800,
        child: Row(
          children: [
            _buildHeaderCell(width: 40, label: '날짜'),
            _buildHeaderCell(width: 70, label: '충전기'),
            _buildHeaderCell(width: 60, label: '차종'),
            _buildHeaderCell(width: 60, label: '충전시각'),
            _buildHeaderCell(width: 60, label: '완료시각'),
            _buildHeaderCell(width: 60, label: '체류장소'),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderCell({
    required double width,
    required String label,
  }) {
    return Container(
      width: width,
      alignment: Alignment.center,
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
    );
  }
}

class ListModel extends StatelessWidget {
  final DateTime selectedDate;

  const ListModel({
    super.key,
    required this.selectedDate,
  });

  @override
  Widget build(BuildContext context) {
    // [추가] 선택한 날짜의 월별 컬렉션 주소
    final String monthAddress = '${selectedDate.year}'
        '${selectedDate.month.toString().padLeft(2, '0')}';

    // [추가] 선택한 날짜의 시작 시간
    final DateTime startDate = DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day,
    );

    // [추가] 다음 날의 시작 시간
    final DateTime endDate = startDate.add(
      const Duration(days: 1),
    );

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection(ELECTRICLIST + monthAddress)
          .where(
            'enter',
            isGreaterThanOrEqualTo: Timestamp.fromDate(startDate),
          )
          .where(
            'enter',
            isLessThan: Timestamp.fromDate(endDate),
          )
          .orderBy('enter')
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
          return Center(
            child: Text(
              '데이터 조회 오류: ${snapshot.error}',
              style: const TextStyle(
                color: Colors.white,
              ),
            ),
          );
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Padding(
            padding: EdgeInsets.all(30),
            child: Center(
              child: Text(
                '해당 날짜의 충전 데이터가 없습니다.',
                style: TextStyle(
                  color: Colors.white,
                ),
              ),
            ),
          );
        }

        final docs = snapshot.data!.docs;

        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: docs.length,
          itemBuilder: (context, index) {
            final data = docs[index].data();

            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10.0),
              child: Padding(
                padding: const EdgeInsets.only(bottom: 15),
                child: Team5ElectricCard(
                  theDay: data['theDay'],
                  chargeNumber: data['chargeNumber'],
                  outTime: data['out'] is Timestamp
                      ? (data['out'] as Timestamp).toDate()
                      : null,
                  inTime: data['enter'],
                  carModel: data['carModel'],
                  selectedLocation: data['selectedLocation'],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
