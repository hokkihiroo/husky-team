import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:team_husky/2car_management_system/team2/team2_adress_const.dart';
import 'package:team_husky/2car_management_system/team2/team2-1/team2_electric.dart';
import 'package:team_husky/2car_management_system/team2/team2-1/team2_ipcha_view.dart';
import 'team2_car_list.dart';
import 'team2_model.dart';
import 'team2_outcar.dart';

class Team2View extends StatefulWidget {
  const Team2View({super.key, required this.name});

  final String name;

  @override
  State<Team2View> createState() => _Team2ViewState();
}

class _Team2ViewState extends State<Team2View> {
  String carNumber = '';
  String CarListAdress = CARLIST + formatTodayDate();
  String Color5List = COLOR5 + formatTodayDate();
  String CarScheduleAdress = formatTodayDate();
  String dayOfWeek = '';
  int bottomAction = 0;

// 이건 브랜드 선택에 사용되는 맵
  Map<String, List<String>> domesticBrands = {};
  Map<String, List<String>> importedFamousBrands = {};
  Map<String, List<String>> otherBrands = {};


  // 이건 시승차 60,70,80,90, 카드 선택 인덱스 값
  int selectedTabIndex = 0;

  @override
  void initState() {
    super.initState();
    DateTime now = DateTime.now();
    dayOfWeek = getDayOfWeek(now);
    _loadBrandModels();
  }

// 브랜드 넣기에 사용하는 브랜드를 각각 담아서 맵에 담는과정

  Future<void> _loadBrandModels() async {
    await fetchBrandsWithModels();
    print('🔥메인뷰 국내: $domesticBrands');
    print('🔥메인뷰 수입유명: $importedFamousBrands');
    print('🔥메인뷰 잡브랜드: $otherBrands');

  }

  Future<void> fetchBrandsWithModels() async {
    final brandCollection = FirebaseFirestore.instance.collection(BRANDMANAGE);
    final brandSnapshots = await brandCollection.get();

    for (var brandDoc in brandSnapshots.docs) {
      final category = brandDoc['category'] ?? '미지정'; // 브랜드명
      final brandType = brandDoc['brandType'] ?? 0;
      final brandId = brandDoc.id;

      final modelSnapshots = await brandCollection
          .doc(brandId)
          .collection('LIST')
          .orderBy('createdAt')
          .get();

      final models = modelSnapshots.docs
          .map((modelDoc) => modelDoc['carModel'] as String)
          .toList();

      // brandType 기준으로 분류
      if (brandType == 1) {
        domesticBrands[category] = models;
      } else if (brandType == 2) {
        importedFamousBrands[category] = models;
      } else if (brandType == 3) {
        otherBrands[category] = models;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Center(
                  child: Text(
                    '제네시스 청주',
                    style: TextStyle(
                      color: Color(0xFFC6A667), // 골드 컬러로 고급스러움 강조
                    ),
                  ),
                ),
              ),
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => Electric()),
                  );
                },
                child: Text(
                  '전기차',
                  style: TextStyle(
                    color: Color(0xFFC6A667), // 골드 컬러로 고급스러움 강조
                    decorationColor: Colors.white,
                    // 줄 색상
                    decorationThickness: 2, // 줄 두께
                  ),
                ),
              ),
            ],
          ),
          iconTheme: IconThemeData(
            color: Color(0xFFC6A667), // 골드 컬러
          ),
          backgroundColor: Colors.black,
          centerTitle: true,
        ),
        body: SingleChildScrollView(
          child: Column(
            children: [
              Divider(
                color: Colors.white, // 선 색상
                thickness: 2.0, // 선 두께
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Text(
                    '입차 대기',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
              SizedBox(
                height: 10,
              ),
              Team2IpchaView(
                name: widget.name,
                domesticBrands: domesticBrands,
                importedFamousBrands: importedFamousBrands,
                otherBrands: otherBrands,
              ),
              SizedBox(
                height: 10,
              ),
              Divider(
                color: Colors.white, // 선 색상
                thickness: 2.0, // 선 두께
              ),
              _LocationName(),
              SizedBox(
                height: 10,
              ),
              _Lists(
                name: widget.name,
                domesticBrands: domesticBrands,
                importedFamousBrands: importedFamousBrands,
                otherBrands: otherBrands,
              ),
              Divider(
                color: Colors.white, // 선 색상
                thickness: 2.0, // 선 두께
              ),
              Row(
                children: [
                  Expanded(
                    child: Center(
                      child: Text(
                        '출차중',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  Expanded(
                    child: Center(
                      child: Text(
                        '(번호순대로 출차하세요)',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(
                height: 10,
              ),
              OutCar(
                name: widget.name,
              ),
              SizedBox(
                height: 20,
              ),
            ],
          ),
        ),
        bottomNavigationBar: bottomOne());
  }

  Widget bottomOne() {
    return BottomAppBar(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          SizedBox(
            width: 5,
          ),
          Expanded(
            flex: 3,
            child: SizedBox(
              height: 80,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  textStyle:
                      TextStyle(fontWeight: FontWeight.w800, fontSize: 25),
                ),
                onPressed: () => doEnterAction('고객차입니다', '번호를 입력해주세요', 1),
                child: Text('ENTER'),
              ),
            ),
          ),
          SizedBox(
            width: 10,
          ),
          Expanded(
            flex: 1,
            child: SizedBox(
              height: 80,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  textStyle:
                      TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => CarList(),
                    ),
                  );
                },
                child: Icon(
                  Icons.description_outlined,
                ),
              ),
            ),
          ),
          SizedBox(
            width: 5,
          ),
        ],
      ),
      color: Colors.black,
    );
  }

  void doEnterAction(topic, hint, color) {
    CarListAdress = CARLIST + formatTodayDate();
    carNumber = '0000';

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: const Color(0xFFF3F1EC),
          elevation: 12,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          titlePadding: const EdgeInsets.fromLTRB(22, 22, 22, 10),
          contentPadding: const EdgeInsets.fromLTRB(22, 8, 22, 12),
          actionsPadding: const EdgeInsets.fromLTRB(22, 0, 22, 22),

          // ==============================
          // 상단 제목 디자인
          // ==============================
          title: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: const Color(0xFF17233C),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.directions_car_rounded,
                  color: Color(0xFFE6D19A),
                  size: 25,
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      topic,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 23,
                        color: Color(0xFF17233C),
                      ),
                    ),
                    const SizedBox(height: 3),
                    const Text(
                      '차량번호를 입력해주세요.',
                      style: TextStyle(
                        fontSize: 12,
                        color: Color(0xFF737B89),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          // ==============================
          // 차량번호 입력 영역
          // ==============================
          content: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 15,
              vertical: 5,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: const Color(0xFFE2E0DA),
              ),
            ),
            child: TextField(
              keyboardType: TextInputType.number,
              autofocus: true,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp('[0-9]')),
              ],
              maxLength: 4,
              style: const TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.w800,
                letterSpacing: 4,
                color: Color(0xFF17233C),
              ),
              textAlign: TextAlign.center,
              decoration: InputDecoration(
                counterText: '',
                border: InputBorder.none,
                hintText: hint,
                hintStyle: const TextStyle(
                  color: Color(0xFFB5BAC3),
                  fontSize: 15,
                  letterSpacing: 0,
                  fontWeight: FontWeight.w500,
                ),
                prefixIcon: const Icon(
                  Icons.pin_outlined,
                  color: Color(0xFFC6A667),
                ),
              ),
              onChanged: (value) {
                carNumber = value;
              },
            ),
          ),

          // ==============================
          // 기존 버튼 기능 유지
          // ==============================
          actions: [
            Column(
              children: [
                Row(
                  children: [
                    // 입력 버튼
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF17233C),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 17),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () async {
                          String documentId =
                              FirebaseFirestore.instance.collection(FIELD).doc().id;

                          try {
                            await FirebaseFirestore.instance
                                .collection(FIELD)
                                .doc(documentId)
                                .set({
                              'carNumber': carNumber,
                              'enterName': '',
                              'name': '',
                              'createdAt': FieldValue.serverTimestamp(),
                              'location': 0,
                              'color': color,
                              'etc': '',
                              'movedLocation': '입차',
                              'wigetName': '',
                              'movingTime': '',
                              'carBrand': '',
                              'carModel': '',
                              'option1': '',
                              'option2': '',
                              'option3': '',
                              'option4': '',
                              'option5': '',
                              'option6': '',
                              'option7': 0,
                              'option8': '',
                              'option9': '',
                              'option10': FieldValue.serverTimestamp(),
                              'option11': '',
                              'option12': '',
                            });
                          } catch (e) {}

                          try {
                            await FirebaseFirestore.instance
                                .collection(CarListAdress)
                                .doc(documentId)
                                .set({
                              'carNumber': carNumber,
                              'enterName': '',
                              'enter': FieldValue.serverTimestamp(),
                              'out': '',
                              'outName': '',
                              'outLocation': 10,
                              'etc': '',
                              'movedLocation': '',
                              'wigetName': '',
                              'movingTime': '',
                              'carBrand': '',
                              'carModel': '',
                            });
                          } catch (e) {}

                          Navigator.pop(context);
                        },
                        child: const Text(
                          '입력',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                Row(
                  children: [
                    // 두 번째 입력 버튼
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFC6A667),
                          foregroundColor: const Color(0xFF17233C),
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 17),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () async {
                          String documentId =
                              FirebaseFirestore.instance.collection(FIELD).doc().id;

                          try {
                            await FirebaseFirestore.instance
                                .collection(FIELD)
                                .doc(documentId)
                                .set({
                              'carNumber': carNumber,
                              'enterName': '',
                              'name': '',
                              'createdAt': FieldValue.serverTimestamp(),
                              'location': 0,
                              'color': color,
                              'etc': '카마스터',
                              'movedLocation': '입차',
                              'wigetName': '',
                              'movingTime': '',
                              'carBrand': '',
                              'carModel': '',
                              'option1': '',
                              'option2': '',
                              'option3': '',
                              'option4': '',
                              'option5': '',
                              'option6': '',
                              'option7': 0,
                              'option8': '',
                              'option9': '',
                              'option10': FieldValue.serverTimestamp(),
                              'option11': '',
                              'option12': '',
                            });
                          } catch (e) {}

                          try {
                            await FirebaseFirestore.instance
                                .collection(CarListAdress)
                                .doc(documentId)
                                .set({
                              'carNumber': carNumber,
                              'enterName': '',
                              'enter': FieldValue.serverTimestamp(),
                              'out': '',
                              'outName': '',
                              'outLocation': 10,
                              'etc': '카마스터',
                              'movedLocation': '',
                              'wigetName': '',
                              'movingTime': '',
                              'carBrand': '',
                              'carModel': '',
                            });
                          } catch (e) {}

                          Navigator.pop(context);
                        },
                        child: const Text(
                          '카마스터',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(width: 10),

                    // 두 번째 취소 버튼
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFC6A667),
                          foregroundColor: const Color(0xFF17233C),
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 17),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () async {
                          String documentId =
                              FirebaseFirestore.instance.collection(FIELD).doc().id;

                          try {
                            await FirebaseFirestore.instance
                                .collection(FIELD)
                                .doc(documentId)
                                .set({
                              'carNumber': carNumber,
                              'enterName': '',
                              'name': '',
                              'createdAt': FieldValue.serverTimestamp(),
                              'location': 0,
                              'color': color,
                              'etc': '작업차량',
                              'movedLocation': '입차',
                              'wigetName': '',
                              'movingTime': '',
                              'carBrand': '',
                              'carModel': '',
                              'option1': '',
                              'option2': '',
                              'option3': '',
                              'option4': '',
                              'option5': '',
                              'option6': '',
                              'option7': 0,
                              'option8': '',
                              'option9': '',
                              'option10': FieldValue.serverTimestamp(),
                              'option11': '',
                              'option12': '',
                            });
                          } catch (e) {}

                          try {
                            await FirebaseFirestore.instance
                                .collection(CarListAdress)
                                .doc(documentId)
                                .set({
                              'carNumber': carNumber,
                              'enterName': '',
                              'enter': FieldValue.serverTimestamp(),
                              'out': '',
                              'outName': '',
                              'outLocation': 10,
                              'etc': '작업차량',
                              'movedLocation': '',
                              'wigetName': '',
                              'movingTime': '',
                              'carBrand': '',
                              'carModel': '',
                            });
                          } catch (e) {}

                          Navigator.pop(context);
                        },
                        child: const Text(
                          '작업차량',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _LocationName extends StatelessWidget {
  const _LocationName({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(5.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Expanded(
            child: Text(
              '가벽',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 25,
              ),
            ),
          ),
          SizedBox(
            width: 5,
          ),
          Expanded(
            child: Text(
              'A존',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 25,
              ),
            ),
          ),
          Expanded(
            child: Text(
              'B존',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 25,
              ),
            ),
          ),
          SizedBox(
            width: 5,
          ),
          Expanded(
            child: Text(
              'B2',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 25,
              ),
            ),
          ),
          SizedBox(
            width: 5,
          ),
          Expanded(
            child: Text(
              '외부',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 25,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Lists extends StatelessWidget {
  final String name;

  final Map<String, List<String>> domesticBrands;
  final Map<String, List<String>> importedFamousBrands;
  final Map<String, List<String>> otherBrands;

  _Lists({
    super.key,
    required this.name,
    required this.domesticBrands,
    required this.importedFamousBrands,
    required this.otherBrands,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            children: [
              CarState(
                name: name,
                location: FIELD,
                reverse: 1,
                check: () {},
                fieldLocation: 1,
                domesticBrands: domesticBrands,
                importedFamousBrands: importedFamousBrands,
                otherBrands: otherBrands,
              ),
            ],
          ),
        ),
        Expanded(
          child: Column(
            children: [
              CarState(
                name: name,
                location: FIELD,
                reverse: 1,
                check: () {},
                fieldLocation: 2,
                domesticBrands: domesticBrands,
                importedFamousBrands: importedFamousBrands,
                otherBrands: otherBrands,
              ),
            ],
          ),
        ),
        Expanded(
          child: Column(
            children: [
              CarState(
                name: name,
                location: FIELD,
                reverse: 1,
                check: () {},
                fieldLocation: 3,
                domesticBrands: domesticBrands,
                importedFamousBrands: importedFamousBrands,
                otherBrands: otherBrands,
              ),
            ],
          ),
        ),
        Expanded(
          child: Column(
            children: [
              CarState(
                name: name,
                location: FIELD,
                reverse: 1,
                check: () {},
                fieldLocation: 4,
                domesticBrands: domesticBrands,
                importedFamousBrands: importedFamousBrands,
                otherBrands: otherBrands,
              ),
            ],
          ),
        ),
        Expanded(
          child: Column(
            children: [
              CarState(
                name: name,
                location: FIELD,
                reverse: 1,
                check: () {},
                fieldLocation: 5,
                domesticBrands: domesticBrands,
                importedFamousBrands: importedFamousBrands,
                otherBrands: otherBrands,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
