import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:team_husky/2car_management_system/team5-Gwangju/team5-1/team5_electric2.dart';
import 'package:team_husky/2car_management_system/team5-Gwangju/team5-1/team5_electric_card.dart';

import '../team5_adress.dart';

class Team5Electric extends StatefulWidget {
  final Map<String, List<String>> domesticBrands;
  final Map<String, List<String>> importedFamousBrands;
  final Map<String, List<String>> otherBrands;

  const Team5Electric(
      {super.key,
      required this.domesticBrands,
      required this.importedFamousBrands,
      required this.otherBrands});

  @override
  State<Team5Electric> createState() => _Team5ElectricState();
}

class _Team5ElectricState extends State<Team5Electric> {
  int selectedTabIndex = 0;

  DateTime selectedDate = DateTime.now();
  String DBAdress = elecToDate();

  // 전달
  void _previousDay() {
    final goToOneMonthAgo = DateTime(
      selectedDate.year,
      selectedDate.month - 1,
      selectedDate.day,
    );
    final year = goToOneMonthAgo.year.toString();
    final month = goToOneMonthAgo.month.toString().padLeft(2, '0');

    setState(() {
      selectedDate = goToOneMonthAgo;
      DBAdress = year + month;
    });
  }

  //다음달로 이동
  void _nextDay() {
    final today = DateTime.now();
    final nextMonth = DateTime(
      selectedDate.year,
      selectedDate.month + 1,
      selectedDate.day,
    );
    final year = nextMonth.year.toString();
    final month = nextMonth.month.toString().padLeft(2, '0');

    setState(() {
      if (nextMonth.isBefore(today)) {
        setState(() {
          selectedDate = nextMonth;
          DBAdress = year + month;
        });
      }
    });
  }

  // 텍스트 만드는 함수 추가
  Future<String> createClipboardText2(String address) async {
    final query = await FirebaseFirestore.instance
        .collection(ELECTRICLIST + address)
        .orderBy('enter')
        .get();

    final count = query.docs.length;

    String year = address.substring(0, 4); // '2025'
    String month = address.substring(4, 6); // '08'

    final buffer = StringBuffer();
    buffer.writeln('$year년 $month월 전기차 충전리스트');
    buffer.writeln('-------------------총 $count대');

    for (int i = 0; i < count; i++) {
      String _getLocationText(int location) {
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

      final doc = query.docs[i];
      final theDay = doc['theDay'];
      final chargeNumber = doc['chargeNumber'];
      final carModel = doc['carModel'];
      final etc = doc['etc'];
      final enter = getInTime(doc['enter']);
      final out = doc['out'] is Timestamp
          ? getOutTime((doc['out'] as Timestamp).toDate())
          : '---';
      final ex = doc['selectedLocation'];
      final selectedLocation = _getLocationText(ex);

      buffer.writeln(
          '$theDay $chargeNumber $carModel $enter $out $selectedLocation');
    }

    return buffer.toString();
  }

  //브랜드 넣는함수 (아래)
  void showBrandSelectDialog(BuildContext rootContext, String id) {
    showDialog(
      context: rootContext,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setState) {
            String? selectedBrand;

            // 탭 인덱스에 따른 브랜드 맵 선택
            Map<String, List<String>> getSelectedBrandMap() {
              if (selectedTabIndex == 0) return widget.domesticBrands;
              if (selectedTabIndex == 1) return widget.importedFamousBrands;
              return widget.otherBrands;
            }

            return AlertDialog(
              title: const Text(
                '브랜드를 선택하세요',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              content: SizedBox(
                width: MediaQuery.of(context).size.width.clamp(0, 290),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    /// 🔘 탭 버튼
                    ToggleButtons(
                      isSelected: [
                        selectedTabIndex == 0,
                        selectedTabIndex == 1,
                        selectedTabIndex == 2,
                      ],
                      onPressed: (index) {
                        setState(() {
                          selectedTabIndex = index;
                        });
                      },
                      borderRadius: BorderRadius.circular(8),
                      selectedColor: Colors.white,
                      fillColor: Colors.blue,
                      color: Colors.black,
                      children: const [
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 30),
                          child: Text('국산'),
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 30),
                          child: Text('수입'),
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 30),
                          child: Text('기타'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    /// 🚗 브랜드 그리드
                    Container(
                      height: 350,
                      decoration: BoxDecoration(
                        color: Colors.black12,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: GridView.count(
                        crossAxisCount: 3,
                        crossAxisSpacing: 8,
                        mainAxisSpacing: 8,
                        padding: const EdgeInsets.all(8),
                        childAspectRatio: 1,
                        children:
                            getSelectedBrandMap().keys.map<Widget>((brand) {
                          return Card(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(6),
                              onTap: () {
                                Navigator.pop(dialogContext); // ✅ 브랜드 다이얼로그 닫기

                                Future.microtask(() {
                                  showDialog(
                                    context: rootContext, // ✅ 화면 context
                                    builder: (BuildContext carDialogContext) {
                                      return carModel(
                                        rootContext,
                                        carDialogContext, // ✅ 전달
                                        brand,
                                        id,
                                        getSelectedBrandMap(),
                                      );
                                    },
                                  );
                                });
                              },
                              child: Center(
                                child: Text(
                                  brand,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('닫기'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  //차종넣는함수(아래)
  Widget carModel(
    BuildContext rootContext,
    BuildContext carDialogContext, // ✅ 추가
    String brand,
    String id,
    Map<String, List<String>> brandModels,
  ) {
    return AlertDialog(
      title: Center(
        child: Text(
          brand,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
      ),
      content: Container(
        height: 360,
        width: MediaQuery.of(rootContext).size.width.clamp(0, 290),
        decoration: BoxDecoration(
          color: Colors.black12,
          borderRadius: BorderRadius.circular(10),
        ),
        child: GridView.count(
          crossAxisCount: 3,
          crossAxisSpacing: 8,
          mainAxisSpacing: 8,
          padding: const EdgeInsets.all(8),
          childAspectRatio: 1,
          children: brandModels[brand]!.map<Widget>((model) {
            return Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () async {
                  var electricListToDate = ELECTRICLIST + elecToDate();
                  Navigator.pop(carDialogContext); // ✅ carModel 닫기

                  try {
                    await FirebaseFirestore.instance
                        .collection(electricListToDate)
                        .doc(id)
                        .update({
                      'carModel': model,
                    });
                  } catch (e) {
                    print('업데이트 에러: $e');
                  }
                },
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Text(
                      model,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
      actions: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            /// 🔙 뒤로 → 브랜드 선택 다시 열기
            TextButton.icon(
              onPressed: () {
                Navigator.pop(carDialogContext); // 차종 닫기
                showBrandSelectDialog(rootContext, id); // 브랜드 다시 열기
              },
              icon: const Icon(Icons.arrow_back),
              label: const Text('뒤로'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(carDialogContext),
              child: const Text('닫기'),
            ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(
          '전기차 충전관리',
          style: TextStyle(
            color: Colors.white,
          ),
        ),
        backgroundColor: Colors.black,
        iconTheme: IconThemeData(color: Colors.white),
        centerTitle: true,
        actions: [
          TextButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => Team5Electric2(),
                ),
              );
            },
            child: Text('일별'),
          ),
          IconButton(
            icon: Icon(Icons.copy),
            onPressed: () async {
              final text = await createClipboardText2(DBAdress);
              Clipboard.setData(ClipboardData(text: text));
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('텍스트가 복사되었습니다!')),
              );
            },
          )
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _DateControl(
              onPressLeft: _previousDay,
              onPressRight: _nextDay,
              selectedDate: selectedDate,
            ),
            _ListState(),
            ListModel(
              adress: DBAdress,
              showBrandSelectDialog: showBrandSelectDialog, // [추가]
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

  const _DateControl(
      {super.key,
      required this.onPressLeft,
      required this.onPressRight,
      required this.selectedDate});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        IconButton(
          icon: Icon(
            Icons.chevron_left_outlined,
            color: Colors.white,
          ),
          onPressed: onPressLeft,
        ),
        Text(
          "${selectedDate.year.toString()}-${selectedDate.month.toString().padLeft(2, '0')}",
          style: TextStyle(color: Colors.white, fontSize: 20),
        ),
        SizedBox(
          width: 2,
        ),
        Text(
          '월',
          style: TextStyle(color: Colors.white, fontSize: 20),
        ),
        IconButton(
          icon: Icon(
            Icons.chevron_right_outlined,
            color: Colors.white,
          ),
          onPressed: onPressRight,
        ),
        SizedBox(
          width: 20,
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

  Widget _buildHeaderCell({required double width, required String label}) {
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
  final void Function(BuildContext, String) showBrandSelectDialog;

  final String adress;
  String dataId = '';
  String carModel = '';
  String enterTime = '';
  String enterName = '';
  DateTime? outTime;
  String theDay = '';
  String outLocation = '';
  String movedLocation = '';
  String wigetName = '';
  String movingTime = '';

  ListModel(
      {super.key, required this.adress, required this.showBrandSelectDialog});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: FirebaseFirestore.instance
          .collection(ELECTRICLIST + adress)
          .orderBy('enter')
          .snapshots(),
      builder: (BuildContext context,
          AsyncSnapshot<QuerySnapshot<Map<String, dynamic>>> snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(
            child: CircularProgressIndicator(),
          );
        }

        final docs = snapshot.data!.docs;
        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: docs.length,
          itemBuilder: (context, index) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10.0),
              child: GestureDetector(
                onTap: () async {
                  var document = docs[index];
                  print(document.id);
                  dataId = document.id;
                  carModel = docs[index]['carModel'];
                  Timestamp sam = docs[index]['enter']; //입차시각
                  enterTime = getInTime(sam); //입차시각 변환코드
                  print(enterTime);
                  theDay = docs[index]['theDay'];
                  //
                  // outTime = docs[index]['out'] is Timestamp
                  //     ? (docs[index]['out'] as Timestamp).toDate()
                  //     : null;
                  //
                  // String outname = docs[index]['outName']; //출차한사람 이름
                  // if (outname == null) {
                  //   outName = '';
                  // } else {
                  //   outName = outname;
                  // }
                  // int location = docs[index]['outLocation']; //출차한위치 이름
                  // outLocation = checkOutLocation(location);
                  //
                  // movedLocation = docs[index]['movedLocation']; //출차한위치 이름
                  // movingTime = docs[index]['movingTime']; //출차한위치 이름
                  // wigetName = docs[index]['wigetName']; //출차한위치 이름
                  //
                  CarInfoDialog(
                    context,
                    dataId,
                    carModel,
                    adress,
                    enterTime,
                    theDay,
                  );
                },
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 15),
                  child: Team5ElectricCard(
                    theDay: docs[index]['theDay'],
                    chargeNumber: docs[index]['chargeNumber'],
                    outTime: docs[index]['out'] is Timestamp
                        ? (docs[index]['out'] as Timestamp).toDate()
                        : null,
                    inTime: docs[index]['enter'],
                    carModel: docs[index]['carModel'],
                    selectedLocation: docs[index]['selectedLocation'],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void CarInfoDialog(
    BuildContext context,
    String id,
    String carNumber,
    String adress,
    String enterTime,
    String theDay,
  ) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return Dialog(
          backgroundColor: Colors.white,
          elevation: 8,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),

            // [수정] 높이 제한 제거 및 스크롤 적용
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // 상단 차량 정보
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              theDay,
                              style: const TextStyle(
                                fontSize: 13,
                                color: Colors.grey,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              '차종: $carModel',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF202632),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // 삭제 버튼
                      TextButton(
                        onPressed: () {
                          Navigator.of(dialogContext).pop();

                          showDialog(
                            context: context,
                            builder: (deleteContext) {
                              return AlertDialog(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                title: const Text('삭제 확인'),
                                content: const Text('정말로 삭제하시겠습니까?'),
                                actions: [
                                  TextButton(
                                    onPressed: () {
                                      Navigator.of(deleteContext).pop();
                                    },
                                    child: const Text('취소'),
                                  ),
                                  TextButton(
                                    onPressed: () async {
                                      try {
                                        await FirebaseFirestore.instance
                                            .collection(ELECTRICLIST + adress)
                                            .doc(id)
                                            .delete();

                                        Navigator.of(deleteContext).pop();
                                        print('삭제 완료');
                                      } catch (e) {
                                        print('삭제 오류: $e');
                                      }
                                    },
                                    child: const Text(
                                      '삭제',
                                      style: TextStyle(color: Colors.red),
                                    ),
                                  ),
                                ],
                              );
                            },
                          );
                        },
                        style: TextButton.styleFrom(
                          backgroundColor: Colors.red.withOpacity(0.08),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: const Text(
                          '삭제',
                          style: TextStyle(
                            color: Colors.red,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 18),
                  const Divider(height: 1),
                  const SizedBox(height: 18),

                  // 완료시간 수정 버튼
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(dialogContext).pop();

                        FixTime(
                          context,
                          dataId,
                          carModel,
                          adress,
                          enterTime,
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF263A5B),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(11),
                        ),
                      ),
                      child: const Text(
                        '완료시간 수정',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  // 충전완료 버튼
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: () async {
                        try {
                          await FirebaseFirestore.instance
                              .collection(ELECTRICLIST + adress)
                              .doc(id)
                              .update({
                            'out': FieldValue.serverTimestamp(),
                          });
                        } catch (e) {
                          print(e);
                        }

                        Navigator.of(dialogContext).pop();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF23845B),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(11),
                        ),
                      ),
                      child: const Text(
                        '충전완료',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  // 브랜드 넣기 버튼
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: () async {
                        Navigator.pop(dialogContext); // ✅ bottomTwo 닫기
                        showBrandSelectDialog(context, id);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFE9EDF2),
                        foregroundColor: const Color(0xFF263A5B),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(11),
                        ),
                      ),
                      child: const Text(
                        '브랜드 수정',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void FixTime(
    BuildContext context,
    String id,
    String carNumber,
    String adress,
    String enterTime,
  ) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Container(
            padding: const EdgeInsets.all(16),
            constraints: BoxConstraints(maxHeight: 400),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // 차량 번호 및 삭제 버튼
                Center(
                  child: Text(
                    '차종: $carModel',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),

                SizedBox(height: 16),

                // ✅ 충전완료 버튼
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      // 여기에 충전 완료 로직 추가 가능

                      try {
                        await FirebaseFirestore.instance
                            .collection(ELECTRICLIST + adress)
                            .doc(id)
                            .update({
                          'out': convertStringTimeToTimestamp(enterTime,
                              addMinutes: 10),
                        });
                      } catch (e) {
                        print(e);
                      }
                      Navigator.of(context).pop(); // 다이얼로그 닫기
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: Text(
                      '충전시작부터 10분뒤',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  height: 15,
                ),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      // 여기에 충전 완료 로직 추가 가능

                      try {
                        await FirebaseFirestore.instance
                            .collection(ELECTRICLIST + adress)
                            .doc(id)
                            .update({
                          'out': convertStringTimeToTimestamp(enterTime,
                              addMinutes: 15),
                        });
                      } catch (e) {
                        print(e);
                      }
                      Navigator.of(context).pop(); // 다이얼로그 닫기
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: Text(
                      '충전시작부터 15분뒤',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  height: 15,
                ),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      // 여기에 충전 완료 로직 추가 가능

                      try {
                        await FirebaseFirestore.instance
                            .collection(ELECTRICLIST + adress)
                            .doc(id)
                            .update({
                          'out': convertStringTimeToTimestamp(enterTime,
                              addMinutes: 20),
                        });
                      } catch (e) {
                        print(e);
                      }
                      Navigator.of(context).pop(); // 다이얼로그 닫기
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: Text(
                      '충전시작부터 20분뒤',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  height: 15,
                ),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      // 여기에 충전 완료 로직 추가 가능

                      try {
                        await FirebaseFirestore.instance
                            .collection(ELECTRICLIST + adress)
                            .doc(id)
                            .update({
                          'out': convertStringTimeToTimestamp(enterTime,
                              addMinutes: 25),
                        });
                      } catch (e) {
                        print(e);
                      }
                      Navigator.of(context).pop(); // 다이얼로그 닫기
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: Text(
                      '충전시작부터 25분뒤',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
