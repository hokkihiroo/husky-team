import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:team_husky/2car_management_system/team5-Gwangju/team5-2/team5_reposi.dart';
import 'package:team_husky/2car_management_system/team5-Gwangju/team5-2/team5_standby_card.dart';

import '../team5_adress.dart';

class Team5Standby extends StatefulWidget {
  final String name;

  const Team5Standby({
    super.key,
    required this.name,
  });

  @override
  State<Team5Standby> createState() => _Team5StandbyState();
}

class _Team5StandbyState extends State<Team5Standby> {










  final repo = Team5Reposi();
  String Color5List = COLOR5 + formatTodayDate();

  String dataId = ''; //차번호 클릭시 그 차번호에 고유 아이디값
  String carNumber = ''; // 차번호 클릭시 차번호 추출
  int location = 0; //차번호 클릭시 그차번호 위치
  String dataAdress = ''; // 차번호 클릭시 나오는 위치 주소값
  int color = 1; //출차누르면 값이 2로 바뀌고 1이아닌색생은 노랑으로 표시
  DateTime dateTime = DateTime.now();
  String name = ''; //픽업 하는 사람 이름
  String etc = ''; // 특이사항
  String remainTime = ''; // 경과시간
  String movedLocation = ''; //과거 이동위치
  String wigetName = ''; //추가할 이름들 뽑음
  String enterName = ''; //추가할 이름들 뽑음
  String movingTime = ''; //이동할 시각들 뽑음
  String carModelFrom = ''; // 눌럿을때 파베에서 차종뽑아서 전연변수에 넣은 값

  late TextEditingController etcController;

  String option1 = ''; //컬러5에 들어갈 문서 필드에서 뽑아낸문서
  int option2 = 0; //하이패스잔액
  int option3 = 0; // 주유잔량
  int option4 = 0; //총킬로수
  String option5 = ''; //시승차 기타
  String option6 = ''; //최근 3종 변경자 이름
  int option7 = 0; //시승차 타입 (고객= 0 시승차 60= 1 70=2 80=3 90=4
  Timestamp? option10; //출차시 시간 다시 입력해서 이거대로 진행하면 순서매길수있음 아웃카에서

  //아래아직없음
  String option8 = '';
  String option9 = '';
  String option11 = '';
  String option12 = '';


  ///////////////////////////////////////////////////

  //주유잔량 하이패스 킬로미터 넣는함수 (아래)
  void showIntInputBottomSheet(
      String carNumber,
      String name,
      int color,
      int location,
      DateTime dateTime,
      String dataId,
      String etc,
      String remainTime,
      String movedLocation,
      String wigetName,
      String movingTime,
      String getMovingTime,
      String carModelFrom,
      String option1,
      int option2,
      int option3,
      int option4,
      String option5,
      BuildContext rootContext, // 화면 context (show용)
      ) {
    final TextEditingController fuelController = TextEditingController();
    final TextEditingController hipassController = TextEditingController();
    final TextEditingController totalKmController = TextEditingController();
    final TextEditingController oilPriceController = TextEditingController();

    showModalBottomSheet(
      context: rootContext,
      isScrollControlled: true,
      backgroundColor: Colors.transparent, // 👈 카드 느낌
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
            top: 50,
          ),
          child: Align(
            alignment: Alignment.topCenter,
            child: Container(
              width: MediaQuery.of(context).size.width.clamp(0, 290), // ⭐ 여기
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    '차량 정보 입력',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),
                  _inputField(
                    controller: fuelController,
                    label: '주유 잔량 (숫자만)',
                    suffix: 'km',
                    maxLength: 4,
                  ),
                  if (name != '주유') ...[
                    const SizedBox(height: 12),
                    _inputField(
                      controller: hipassController,
                      label: '하이패스 (숫자만)',
                      suffix: '원',
                      maxLength: 6,
                    ),
                  ],
                  const SizedBox(height: 12),
                  _inputField(
                    controller: totalKmController,
                    label: '총 킬로수 (숫자만)',
                    suffix: 'km',
                    maxLength: 6,
                  ),
                  // 🔧 [수정] 주유일 때만 주유금액 입력칸 표시
                  if (name == '주유') ...[
                    const SizedBox(height: 12),
                    _inputField(
                      controller: oilPriceController,
                      label: '주유금액 (숫자만)',
                      suffix: '원',
                      maxLength: 6,
                    ),
                  ],

                  const SizedBox(height: 24),
                  SizedBox(
                    height: 48,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        ElevatedButton(
                          onPressed: () {
                            Navigator.pop(context);
                          },
                          child: Text('취소'),
                        ),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.black,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () async {
                            if (fuelController.text.isEmpty ||
                                totalKmController.text.isEmpty ||
                                (name != '주유' &&
                                    hipassController.text.isEmpty)) {
                              return;
                            }
                            // 🔧 [추가 위치 ⭐ 여기 ⭐]
                            if (name == '주유' &&
                                oilPriceController.text.isEmpty) {
                              return;
                            }
                            final int fuel = int.parse(fuelController.text);
                            final int hiPass = name == '주유'
                                ? option2
                                : int.parse(hipassController.text);

                            final int totalKm =
                            int.parse(totalKmController.text);
                            int? oilPriceValue; // 🔧 [수정] 실제 저장할 값
                            if (name == '주유' &&
                                oilPriceController.text.isNotEmpty) {
                              oilPriceValue =
                                  int.parse(oilPriceController.text);
                            }

                            // 🔥 Firebase 저장
                            Navigator.pop(sheetContext);

                            try {
                              await FirebaseFirestore.instance
                                  .collection(TEAM5FIELD)
                                  .doc(dataId)
                                  .update({
                                'location': 11,
                                'name': '',
                                'etc': '',
                                'option1': '', //필드에 있는 옵션1은 컬러5에 넣을 문서데이터저장
                                'option2': hiPass, //하이패스
                                'option3': fuel, //기름잔량
                                'option4': totalKm, //총거리
                                'option5': '', //  기본시승 비교시승 비대면시승 등등
                                'option8': '', //  A-1 A-2 C D
                                'option9': '', //  시승예약자 성함
                              });
                            } catch (e) {
                              print('문서 삭제 오류: $e');
                            }
                            //상태 리스트
                            try {
                              await repo.createData(
                                dataId: dataId,
                                state: '시승복귀(B1)',
                                wayToDrive: option5,
                                totalKmBefore: option4,
                                leftGasBefore: option3,
                                hiPassBefore: option2,
                                totalKmAfter: totalKm,
                                leftGasAfter: fuel,
                                hiPassAfter: hiPass,
                                finishdName: widget.name,
                                oilPriceValue: oilPriceValue,
                                wayToDrive2: option8,
                              );
                            } catch (e) {
                              print('문서 삭제 오류: $e');
                            }

                            try {
                              await FirebaseFirestore.instance
                                  .collection(Color5List)
                                  .doc(option1) //field컬렉션에 저장된 컬러5에 저장할 문서 아이디
                                  .update({
                                'out': FieldValue.serverTimestamp(),
                                'outName': name,
                                'outLocation': location,
                                'wigetName': wigetName,
                                'etc': etc,
                                'totalKmAfter': totalKm,
                                'leftGasAfter': fuel,
                                'hiPassAfter': hiPass,
                                'option1': widget.name,
                                //최종 3종 데이터 변경자
                                'option2': name == '주유' ? oilPriceValue : 0,
                                //컬러5에 주유한금액들어감
                                'option5': option5,
                                //기본시승 비교시승 비대면
                                'option8': option8,
                                // C D A-1
                                'option9': option9,
                                //시승예약자 성함
                              });
                            } catch (e) {
                              await FirebaseFirestore.instance
                                  .collection(Color5List)
                                  .doc(option1)
                                  .set({
                                'carNumber': carNumber,
                                'enterName': '',
                                //자가주차하면 여기에 자가라고 들어가게함/시승차는 자기이름들어감
                                'enter': Timestamp.fromDate(
                                  DateTime(2026, 1, 1, 0, 0, 0), // 00:00:00
                                ),

                                'out': FieldValue.serverTimestamp(),
                                'outName': name,
                                'outLocation': location,
                                'etc': etc,
                                'movedLocation': '',
                                'wigetName': wigetName,
                                'movingTime': Timestamp.fromDate(
                                  DateTime(2026, 1, 1, 0, 0, 0), // 00:00:00
                                ),
                                'carBrand': '제네시스',
                                'carModel': carModelFrom,
                                'totalKm': option4,
                                'leftGas': option3,
                                'hiPass': option2,
                                'totalKmAfter': totalKm,
                                'leftGasAfter': fuel,
                                'hiPassAfter': hiPass,
                                'option1': widget.name,
                                //최종 3종 데이터 변경자
                                'option2': name == '주유' ? oilPriceValue : 0,
                                //주유금액
                                'option5': option5,
                                //현재 시승상태 대면 비대면 현장
                                'option8': option8,
                                // 시승상태 A-1 A-2 C D
                                'option9': option9,
                                //시승예약자 성함

                                //아래는 아직없음
                                'option3': '',
                                'option4': '',
                                'option6': '',
                                'option7': '',
                              });
                            }

                            bottomColor5Final(
                                carNumber,
                                name,
                                color,
                                location,
                                dateTime,
                                dataId,
                                etc,
                                remainTime,
                                movedLocation,
                                wigetName,
                                movingTime,
                                getMovingTime,
                                carModelFrom,
                                option1,
                                option2,
                                option3,
                                option4,
                                option5,
                                rootContext,
                                fuel,
                                hiPass,
                                totalKm,
                                oilPriceValue);
                          },
                          child: const Text(
                            '저장',
                            style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.yellow),
                          ),
                        ),
                      ],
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

  Widget _inputField({
    required TextEditingController controller, //이함수는 상잔 주유잔량 하이패스 킬로미터 내용그리는함수
    required String label,
    required int maxLength,
    String? suffix,
  }) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(maxLength),
      ],
      decoration: InputDecoration(
        labelText: label,
        suffixText: suffix,
        // ⭐ 여기
        filled: true,
        fillColor: Colors.grey.shade100,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  void bottomColor5Final(
      String carNumber,
      String name,
      int color,
      int location,
      DateTime dateTime,
      String dataId,
      String etc,
      String remainTime,
      String movedLocation,
      String wigetName,
      String movingTime, //최신화된 3대 (하이패스 총킬로수 주유잔량) 최종적용 함수
      String getMovingTime,
      String carModelFrom,
      String option1,
      int option2,
      int option3,
      int option4,
      String option5,
      BuildContext rootContext, // 화면 context (show용)
      int fuel,
      int hiPass,
      int totalKm,
      int? oilPrice,
      ) {
    showDialog(
      context: rootContext,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text(
            '변경 내용 확인',
            style: TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '입력한 정보가 아래와 같이 반영되었습니다.',
                style: TextStyle(fontSize: 14),
              ),
              SizedBox(height: 16),

              // 헤더
              Row(
                children: [
                  SizedBox(
                      width: 70,
                      child: Text('메뉴',
                          style: TextStyle(fontWeight: FontWeight.bold))),
                  Expanded(
                      child: Text('전',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontWeight: FontWeight.bold))),
                  Expanded(
                      child: Text('후',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontWeight: FontWeight.bold))),
                ],
              ),
              SizedBox(height: 8),
              Divider(),

              // 주유 잔량
              Row(
                children: [
                  SizedBox(width: 70, child: Text('주유 잔량')),
                  Expanded(
                      child:
                      Text(formatKm(option3), textAlign: TextAlign.center)),
                  Expanded(
                      child: Text(formatKm(fuel), textAlign: TextAlign.center)),
                ],
              ),
              SizedBox(height: 8),

              // 하이패스
              Row(
                children: [
                  SizedBox(width: 70, child: Text('하이패스')),
                  Expanded(
                      child: Text(formatWon(option2),
                          textAlign: TextAlign.center)),
                  Expanded(
                      child:
                      Text(formatWon(hiPass), textAlign: TextAlign.center)),
                ],
              ),
              SizedBox(height: 8),

              // 총 킬로수
              Row(
                children: [
                  SizedBox(width: 70, child: Text('총 킬로수')),
                  Expanded(
                      child:
                      Text(formatKm(option4), textAlign: TextAlign.center)),
                  Expanded(
                      child:
                      Text(formatKm(totalKm), textAlign: TextAlign.center)),
                ],
              ),
              SizedBox(height: 8),
              if (oilPrice != null) ...[
                Row(
                  children: [
                    const SizedBox(width: 70, child: Text('주유금액')),
                    const Expanded(
                      child: SizedBox(), // ⭐ 빈 칸 유지
                    ),
                    Expanded(
                      child: Text(
                        formatWon(oilPrice),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 8),
              ],
              Row(
                children: [
                  const SizedBox(width: 70, child: Text('변경한 사람')),
                  const Expanded(
                    child: SizedBox(), // ⭐ 빈 칸 유지
                  ),
                  Expanded(
                    child: Text(
                      widget.name,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                TextButton(
                  style: TextButton.styleFrom(
                    backgroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: () {
                    Navigator.pop(dialogContext);
                  },
                  child: const Text(
                    '확인',
                    style: TextStyle(
                      color: Colors.yellow,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
  ////////////////////////////////////////////////////////////////




  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: FirebaseFirestore.instance
          .collection(TEAM5FIELD)
          .where('color', isEqualTo: 5)
          .orderBy('createdAt')
          .snapshots(),
      builder: (BuildContext context,
          AsyncSnapshot<QuerySnapshot<Map<String, dynamic>>> snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(
            child: CircularProgressIndicator(),
          );
        }

        final docs = snapshot.data!.docs;

        final List<QueryDocumentSnapshot> displayList = docs.where((doc) {
          final int docLocation = doc['location'];
          return docLocation == 0 || docLocation == 5;
        }).toList();

        return GridView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 10.0),
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4, // 가로 아이템 개수
            crossAxisSpacing: 10.0, // 가로 간격
            mainAxisSpacing: 18.0, // 세로 간격
            childAspectRatio: 1.6, // 아이템의 가로세로 비율
          ),
          itemCount: displayList.length,
          itemBuilder: (context, index) {
            return GestureDetector(
              onTap: () async {
                //  활성화 시키면 bar 가 바뀜 데이터 클릭시마다
                Color5List = COLOR5 + formatTodayDate();
                var document = displayList[index];
                dataId = document.id;
                print(dataId);
                name = displayList[index]['name'];
                enterName = displayList[index]['enterName'];
                carNumber = displayList[index]['carNumber'];
                carModelFrom = displayList[index]['carModel'];
                location = displayList[index]['location'];
                color = displayList[index]['color'];
                etc = displayList[index]['etc'];
                wigetName = displayList[index]['wigetName'];
                movedLocation = displayList[index]['movedLocation'];
                Timestamp createdAt = displayList[index]['createdAt'];
                dateTime = createdAt.toDate();
                remainTime = getRemainTime(dateTime);
                //     dataAdress = CheckLocation(location); //파이어베이스 데이터주소

                String getMovingTime = getTodayTime();
                final BuildContext rootContext = context;

                option1 = displayList[index]['option1']; //시승차 컬러5에 넣는 문서주소
                option2 =
                    int.tryParse(displayList[index]['option2'].toString()) ??
                        0; //하이패스 잔액
                option3 =
                    int.tryParse(displayList[index]['option3'].toString()) ??
                        0; //주유잔량
                option4 =
                    int.tryParse(displayList[index]['option4'].toString()) ??
                        0; //총킬로수
                option5 = displayList[index]['option5']; //시승차 기타
                option6 = displayList[index]['option6']; //3종 최근변경자 이름
                option7 = displayList[index]
                    ['option7']; //시승차 타입 (고객= 0 시승차 60= 1 70=2 80=3 90=4
                option8 = displayList[index]['option8']; //시승차 A-1 A-2 C D
                option9 = displayList[index]['option9']; //시승예약고객 성함
                option10 =
                    displayList[index]['option10'] as Timestamp?; //출차시 사용할시간
                //아래없음

                option11 = displayList[index]['option11']; //시승차 예비용
                option12 = displayList[index]['option12']; //시승차 예비용

                showDialog(
                  context: rootContext,
                  builder: (BuildContext context) {
                    return bottomColor5(
                      carNumber,
                      name,
                      color,
                      location,
                      dateTime,
                      dataId,
                      etc,
                      remainTime,
                      movedLocation,
                      wigetName,
                      movingTime,
                      getMovingTime,
                      carModelFrom,
                      option1,
                      option2,
                      //하이패스
                      option3,
                      //주유
                      option4,
                      //총킬로수
                      option5,
                      //기타
                      option6,
                      //3대 변경자
                      option9, //시승예약고객 성함
                    );
                  },
                );
              },
              child: Team5StandByCard(
                carNumber: displayList[index]['carNumber'],
                name: displayList[index]['name'],
                color: displayList[index]['color'],
                etc: displayList[index]['etc'],
                carBrand: displayList[index]['carBrand'],
                carModel: displayList[index]['carModel'],
                location: displayList[index]['location'],
                option9: displayList[index]['option9'],
              ),
            );
          },
        );
      },
    );
  }

  Widget bottomColor5(
    String carNumber,
    String name,
    int color,
    int location,
    DateTime dateTime,
    String dataId,
    String etc,
    String remainTime,
    String movedLocation,
    String wigetName,
    String movingTime,
    String getMovingTime,
    String carModelFrom,
    String option1,
    int option2, //하이패스
    int option3, //주유잔량
    int option4, //총킬로수
    String option5, //기타
    String option6, //3대변경자
    String option9, //3대변경자
  ) {
    return AlertDialog(
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '차종: $carModelFrom',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey[700],
                  ),
                ),
                Text(
                  '차량번호: $carNumber',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey[700],
                  ),
                ),
                Text(
                  '상태: $option5 $option8',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey[700],
                  ),
                ),
                Text(
                  '',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey[700],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '주유잔량: ${formatKm(option3)}',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey[700],
                  ),
                ),
                Text(
                  '하이패스: ${formatWon(option2)}',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey[700],
                  ),
                ),
                Text(
                  '총킬로수: ${formatKm(option4)}',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey[700],
                  ),
                ),
                Text(
                  '예약자:    $option9',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey[700],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      content: Container(
        width: MediaQuery.of(context).size.width.clamp(0, 290),
        height: 250,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () async {
                      try {
                        await FirebaseFirestore.instance
                            .collection(TEAM5FIELD)
                            .doc(dataId)
                            .update({
                          'location': 11,
                          'name': '',
                          'option1': '', //필드에 옵션1은 컬러5에 들어갈 문서 ID임
                          'option5': '', //시승상태  기본 비대면 등등
                          'option8': '', //C D A-1
                          'option9': '', //예약자성함
                        });
                      } catch (e) {
                        print(e);
                      }
                      Navigator.pop(context);
                      try {
                        await FirebaseFirestore.instance
                            .collection(Color5List)
                            .doc(option1)
                            .delete();
                      } catch (e) {
                        print('데이터가 존재하지 않습니다');
                      }
                      await repo.createData(
                        dataId: dataId,
                        state: '시승취소(B1)',
                        wayToDrive: option5,
                        totalKmBefore: option4,
                        leftGasBefore: option3,
                        hiPassBefore: option2,
                        wayToDrive2: '시승취소',
                        repairName: widget.name,
                      );
                    },
                    child: Text(
                      '시승취소',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 20),
                      backgroundColor: Colors.deepOrange,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(
              height: 10,
            ),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blueGrey,
                      padding: const EdgeInsets.symmetric(
                        vertical: 17,
                      ),
                      minimumSize: const Size(0, 54),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      textStyle: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                    onPressed: () {
                      String tempEtc = option9 ?? '';

                      showDialog(
                        context: context,
                        builder: (dialogContext) {
                          return AlertDialog(
                            title: const Text('고객성함'),
                            content: SizedBox(
                              width: MediaQuery.of(dialogContext)
                                  .size
                                  .width
                                  .clamp(0, 290),
                              child: TextFormField(
                                initialValue: tempEtc,
                                maxLength: 4,
                                decoration: const InputDecoration(
                                  hintText: '고객성함 입력',
                                  counterText: '',
                                ),
                                onChanged: (value) {
                                  tempEtc = value;
                                },
                              ),
                            ),
                            actions: [
                              TextButton(
                                onPressed: () {
                                  Navigator.pop(dialogContext);
                                },
                                child: const Text('취소'),
                              ),
                              ElevatedButton(
                                onPressed: () async {
                                  final String newEtc = tempEtc.trim();

                                  try {
                                    await FirebaseFirestore.instance
                                        .collection(TEAM5FIELD)
                                        .doc(dataId)
                                        .update({
                                      'option9': newEtc,
                                    });

                                    setState(() {
                                      etc = newEtc;
                                    });

                                    Navigator.pop(dialogContext);
                                  } catch (e) {
                                    print(e);
                                  }
                                  Navigator.pop(context);
                                },
                                child: const Text('등록'),
                              ),
                            ],
                          );
                        },
                      );
                    },
                    child: const Text(
                      '고객이름넣기',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  width: 10,
                ),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(
                        vertical: 17,
                      ),
                      minimumSize: const Size(0, 54),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      textStyle: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                    onPressed: () {
                      Navigator.pop(context);
                      etcController.text = etc;

                      setState(() {
                        showDialog(
                          context: context,
                          builder: (BuildContext context) {
                            return AlertDialog(
                              title: const Text('특이사항'),
                              content: Container(
                                width: MediaQuery.of(context)
                                    .size
                                    .width
                                    .clamp(0, 290),
                                height: 150,
                                child: Column(
                                  children: [
                                    TextField(
                                      controller: etcController,
                                      maxLength: 13,
                                      decoration: const InputDecoration(
                                        hintText: '특이사항 13자까지가능',
                                      ),
                                      onChanged: (value) {
                                        etc = value;
                                      },
                                    ),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: ElevatedButton(
                                            onPressed: () async {
                                              Navigator.pop(context);

                                              try {
                                                await FirebaseFirestore.instance
                                                    .collection(TEAM5FIELD)
                                                    .doc(dataId)
                                                    .update({
                                                  'etc': etc,
                                                });
                                              } catch (e) {
                                                print(e);
                                              }
                                            },
                                            child: const Text('등록'),
                                          ),
                                        ),
                                        const SizedBox(
                                          width: 20,
                                        ),
                                        Expanded(
                                          child: ElevatedButton(
                                            onPressed: () {
                                              Navigator.pop(context);
                                            },
                                            child: const Text('취소'),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        );
                      });
                    },
                    child: const Text(
                      '특이사항입력하기',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Colors.yellow,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(
              height: 10,
            ),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      // 현재 시승 정보창 닫기
                      Navigator.pop(context);

                      // 차량 정보 입력 함수 실행
                      showIntInputBottomSheet(
                        carNumber,
                        name,
                        color,
                        location,
                        dateTime,
                        dataId,
                        etc,
                        remainTime,
                        movedLocation,
                        wigetName,
                        movingTime,
                        getMovingTime,
                        carModelFrom,
                        option1,
                        option2,
                        option3,
                        option4,
                        option5,
                        context,
                      );
                    },
                    child: Text(
                      '시승완료',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 20),
                      backgroundColor: Colors.yellow,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(
              height: 10,
            ),
            Text(
              '$etc',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
