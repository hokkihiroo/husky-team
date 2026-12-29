import 'dart:async';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:team_husky/2car_management_system/team5-Gwangju/team5-1/team5_1_message.dart';
import 'package:team_husky/2car_management_system/team5-Gwangju/team5-1/team5_carList.dart';
import 'package:team_husky/2car_management_system/team5-Gwangju/team5-1/team5_electric.dart';
import 'package:team_husky/2car_management_system/team5-Gwangju/team5-1/team5_ipcha_view.dart';
import 'package:team_husky/2car_management_system/team5-Gwangju/team5-1/team5_model.dart';
import 'package:team_husky/2car_management_system/team5-Gwangju/team5-1/team5_outCar.dart';
import 'package:team_husky/2car_management_system/team5-Gwangju/team5-1/team5_search.dart';
import 'package:team_husky/2car_management_system/team5-Gwangju/team5-1/team5_smoking.dart';
import 'package:team_husky/2car_management_system/team5-Gwangju/team5_adress.dart';

class Team5Mainview extends StatefulWidget {
  const Team5Mainview({super.key, required this.name, required this.email});

  final String name;
  final String email;

  @override
  State<Team5Mainview> createState() => _Team5MainviewState();
}

class _Team5MainviewState extends State<Team5Mainview> {
  String carNumber = '';
  String CarListAdress = TEAM5CARLIST + formatTodayDate();
  String Color5List = COLOR5 + formatTodayDate();
  String CarScheduleAdress = formatTodayDate();
  String dayOfWeek = '';
  int bottomAction = 0;

  // 흡연 상태
  bool isSmoking = false;

// 사진 업로드 중복 실행 방지
  bool isUploading = false;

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

    if (widget.email == 'gj@teamhusky.co.kr') {
      _listenMessage();
    }
  }

  // 페이지 종료 시 Firestore 메시지 구독 해제
  @override
  void dispose() {
    messageSubscription?.cancel();
    messageSubscription = null;

    debugPrint('메시지 실시간 감지 구독 해제');

    super.dispose();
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

  ////////////////////////////////////////////
  // 지엠컴에 쪽지보내는기능
  void _showMessageDialog() {
    if (widget.email != 'gj@teamhusky.co.kr') {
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
              '지엠컴에 보내는 공식쪽지는 \n인포에서만 가능합니다.',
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
                  style: TextStyle(color: Color(0xFFFFC107)),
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
        return const Team5_1Message();
      },
    );
  }

  //////////////////////////////////////////////////////////
  // 메시지 실시간 감지 구독
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>?
      messageSubscription;

  // 마지막으로 확인한 메시지 시간
  DateTime? lastMessageTime;

  // 마지막으로 확인한 메시지 ID
  String? lastMessageId;

// Firestore 메시지 실시간 감지
  void _listenMessage() {
    print('메시지 실시간감지 시작');
    messageSubscription =
        FirebaseFirestore.instance.doc(MESSAGE1).snapshots().listen((snapshot) {
      if (!snapshot.exists) return;

      final data = snapshot.data();

      if (data == null) return;

      final message = data['message'] ?? '';
      final messageId = data['messageId'] ?? '';

      if (message.toString().isEmpty || messageId.toString().isEmpty) {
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
          // 새 메시지 도착 시 알림음
          SystemSound.play(SystemSoundType.alert);
          _showReceivedMessage(message.toString());
        }
      }
    }, onError: (error) {
      debugPrint('메시지 감지 오류: $error');
    });
  }

///////////////////////////////////////////////////////////////////////////////
  // 확인했습니다 자동 답변 전송
  Future<void> _sendConfirmMessage() async {
    try {
      await FirebaseFirestore.instance.doc(MESSAGE2).set({
        'message': '넵 확인했습니다!',
        'createdAt': FieldValue.serverTimestamp(),
        'messageId': DateTime.now().microsecondsSinceEpoch.toString(),
        'from': '팀허스키',
      });

      debugPrint('확인했습니다. 답변 전송 완료');
    } catch (e) {
      debugPrint('답변 전송 실패: $e');
    }
  }

///////////////////////////////////////////////////////////
  // 메시지 수신될때  다이얼로그 띄우기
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

////////////////////////////////////////////////////////////////////////////////

// 사진 선택 및 업로드
  Future<void> _pickAndUploadImage() async {
    if (isUploading) return;

    try {
      // 1. 갤러리에서 사진 선택
      final XFile? pickedFile = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );

      if (pickedFile == null) return;

      final File imageFile = File(pickedFile.path);

      if (!mounted) return;

      // 2. 선택한 사진 미리보기 및 업로드 확인
      final bool? confirm = await showDialog<bool>(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            title: const Text('사진 업로드'),
            content: Image.file(
              imageFile,
              fit: BoxFit.contain,
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext, false);
                },
                child: const Text('취소'),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext, true);
                },
                child: const Text('업로드'),
              ),
            ],
          );
        },
      );

      if (confirm != true || !mounted) return;

      setState(() {
        isUploading = true;
      });

      // 3. Firebase Storage에 업로드
      // 항상 같은 경로와 파일명을 사용하므로 기존 사진이 교체됨
      final storageRef = FirebaseStorage.instance
          .ref()
          .child('team5_timeline/current_photo.jpg');

      await storageRef.putFile(imageFile);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('사진이 업로드되었습니다.'),
        ),
      );
    } catch (e) {
      debugPrint('사진 업로드 오류: $e');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('사진 업로드에 실패했습니다.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isUploading = false;
        });
      }
    }
  }

  // =========================
// 타임라인 사진 조회
// =========================
  Future<void> _showTimelineImage() async {
    try {
      final storageRef = FirebaseStorage.instance
          .ref()
          .child('team5_timeline/current_photo.jpg');

      // Firebase Storage에서 사진 데이터 가져오기
      final Uint8List? imageData = await storageRef.getData(
        15 * 1024 * 1024,
      );

      if (!mounted) return;

      if (imageData == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('등록된 타임라인 사진이 없습니다.'),
          ),
        );
        return;
      }

      // 사진 표시
      showDialog(
        context: context,
        barrierColor: Colors.black,
        builder: (dialogContext) {
          return Dialog.fullscreen(
            backgroundColor: Colors.black,
            child: Stack(
              children: [
                // 화면 전체 사진 영역
                Positioned.fill(
                  child: Dismissible(
                    key: const ValueKey('timeline-image'),
                    direction: DismissDirection.down,
                    dismissThresholds: const {
                      DismissDirection.down: 0.15,
                    },
                    onDismissed: (_) {
                      Navigator.pop(dialogContext);
                    },
                    child: InteractiveViewer(
                      minScale: 1,
                      maxScale: 4,
                      child: SizedBox(
                        width: double.infinity,
                        height: double.infinity,
                        child: Image.memory(
                          imageData,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                  ),
                ),

                // 닫기 버튼
                Positioned(
                  top: 45,
                  right: 18,
                  child: InkWell(
                    onTap: () => Navigator.pop(dialogContext),
                    borderRadius: BorderRadius.circular(30),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.55),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.close,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      );
    } on FirebaseException catch (e) {
      if (!mounted) return;

      if (e.code == 'object-not-found') {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('등록된 타임라인 사진이 없습니다.'),
          ),
        );
      } else {
        debugPrint('타임라인 사진 조회 오류: ${e.message}');

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('사진을 불러오지 못했습니다.'),
          ),
        );
      }
    } catch (e) {
      debugPrint('타임라인 사진 조회 오류: $e');
    }
  }

  ////////////////////////////////////////////////////////////////////////

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          title: const Text(
            '제네시스 광주',
            style: TextStyle(
              color: Colors.yellow,
              fontWeight: FontWeight.bold,
              fontSize: 20,
            ),
          ),
          centerTitle: true,
          titleSpacing: 0,

          // 왼쪽: 뒤로가기 + 메시지
          leadingWidth: 110,
          leading: Row(
            children: [
              IconButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                icon: const Icon(
                  Icons.arrow_back,
                  color: Color(0xFFFFC107),
                ),
              ),
              IconButton(
                onPressed: _showMessageDialog,
                icon: const Icon(
                  Icons.message,
                  color: Color(0xFFFFC107),
                  size: 23,
                ),
                tooltip: '메시지 보내기',
              ),
            ],
          ),

          // 오른쪽: 전기차
          actions: [
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => Team5Electric(
                      domesticBrands: domesticBrands,
                      importedFamousBrands: importedFamousBrands,
                      otherBrands: otherBrands,
                    ),
                  ),
                );
              },
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Center(
                  child: Text(
                    '전기차',
                    style: TextStyle(
                      color: Colors.yellow,
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                    ),
                  ),
                ),
              ),
            ),
          ],

          backgroundColor: Colors.black,
          iconTheme: const IconThemeData(
            color: Color(0xFFC6A667),
          ),
        ),
        body: SingleChildScrollView(
          child: Column(
            children: [
              Divider(
                color: Colors.white, // 선 색상
                thickness: 2.0, // 선 두께
              ),
              Row(
                children: [
                  // 왼쪽 흡연 버튼 + 이름
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const SizedBox(width: 10),

                          InkWell(
                            borderRadius: BorderRadius.circular(10),
                            onTap: () async {
                              final doc =
                                  FirebaseFirestore.instance.doc(SMOKING);

                              try {
                                final snapshot = await doc.get();
                                final currentName =
                                    snapshot.data()?['name']?.toString() ?? '';

                                await doc.update({
                                  'name':
                                      currentName.isEmpty ? widget.name : '',
                                });

                                if (!mounted) return;

                                setState(() {
                                  isSmoking = currentName.isEmpty;
                                });
                              } catch (e) {
                                debugPrint('흡연 상태 변경 오류: $e');
                              }
                            },
                            child: Container(
                              padding: const EdgeInsets.all(7),
                              decoration: BoxDecoration(
                                color: isSmoking
                                    ? const Color(0xFFC6A667)
                                    : Colors.white.withOpacity(0.12),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Text(
                                '🚬',
                                style: TextStyle(fontSize: 19),
                              ),
                            ),
                          ),

                          const SizedBox(width: 8),

                          // 흡연 중인 직원 이름 실시간 표시
                          Team5Smoking(
                            stream: FirebaseFirestore.instance
                                .doc(SMOKING)
                                .snapshots(),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // 중앙 입차 대기
                  Expanded(
                    child: Center(
                      child: GestureDetector(
                        onTap: () {
                          showDialog(
                            context: context,
                            builder: (context) {
                              return const Team5Search();
                            },
                          );
                        },
                        child: Text(
                          '번호검색',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),

                  // 오른쪽 타임라인 + 사진 추가
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          // 타임라인
                          InkWell(
                            borderRadius: BorderRadius.circular(8),
                            onTap: _showTimelineImage,
                            child: const Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: 5,
                                vertical: 6,
                              ),
                              child: Text(
                                '타임라인',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(width: 5),

                          // 사진 추가
                          InkWell(
                            borderRadius: BorderRadius.circular(8),
                            onTap: isUploading ? null : _pickAndUploadImage,
                            child: Container(
                              padding: const EdgeInsets.all(5),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.12),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: isUploading
                                  ? const SizedBox(
                                      width: 19,
                                      height: 19,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Icon(
                                      Icons.add,
                                      size: 19,
                                      color: Colors.white,
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(
                height: 10,
              ),
              Team5IpchaView(
                name: widget.name,
                domesticBrands: domesticBrands,
                importedFamousBrands: importedFamousBrands,
                otherBrands: otherBrands,
                email: widget.email,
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
                email: widget.email,
              ),
              Divider(
                color: Colors.white, // 선 색상
                thickness: 2.0, // 선 두께
              ),
              SizedBox(
                height: 10,
              ),
              Team5Outcar(
                name: widget.name,
                email: widget.email,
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
                      builder: (context) => Team5CarList(),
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
    CarListAdress = TEAM5CARLIST + formatTodayDate();
    carNumber = '0000';

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: const Color(0xFFF3F1EC),
          surfaceTintColor: Colors.transparent,
          elevation: 12,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          titlePadding: const EdgeInsets.fromLTRB(22, 24, 22, 8),
          contentPadding: const EdgeInsets.fromLTRB(22, 10, 22, 8),
          actionsPadding: const EdgeInsets.fromLTRB(22, 8, 22, 22),

          // 제목
          title: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: const Color(0xFF17233C),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.directions_car_filled_outlined,
                  color: Color(0xFFE6D19A),
                  size: 23,
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Text(
                  topic,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 23,
                    color: Color(0xFF17233C),
                  ),
                ),
              ),
            ],
          ),

          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '차량번호를 입력해주세요.',
                style: TextStyle(
                  fontSize: 13,
                  color: Color(0xFF737B89),
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 13),

              // 차량번호 입력창
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: const Color(0xFFE0DDD5),
                  ),
                ),
                child: TextField(
                  keyboardType: TextInputType.number,
                  autofocus: true,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp('[0-9]')),
                  ],
                  maxLength: 4,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 5,
                    color: Color(0xFF17233C),
                  ),
                  decoration: InputDecoration(
                    hintText: hint,
                    hintStyle: const TextStyle(
                      fontSize: 15,
                      letterSpacing: 0,
                      color: Color(0xFFB0B3B9),
                    ),
                    counterText: '',
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 17,
                    ),
                  ),
                  onChanged: (value) {
                    carNumber = value;
                  },
                ),
              ),
            ],
          ),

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
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () async {
                          String documentId = FirebaseFirestore.instance
                              .collection(TEAM5FIELD)
                              .doc()
                              .id;

                          try {
                            await FirebaseFirestore.instance
                                .collection(TEAM5FIELD)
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
                SizedBox(
                  height: 5,
                ),
                Row(
                  children: [
                    // 입력 버튼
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
                          String documentId = FirebaseFirestore.instance
                              .collection(TEAM5FIELD)
                              .doc()
                              .id;

                          try {
                            await FirebaseFirestore.instance
                                .collection(TEAM5FIELD)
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

                    // 취소 버튼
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
                          String documentId = FirebaseFirestore.instance
                              .collection(TEAM5FIELD)
                              .doc()
                              .id;

                          try {
                            await FirebaseFirestore.instance
                                .collection(TEAM5FIELD)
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
                SizedBox(
                  height: 5,
                ),
                Row(
                  children: [
                    // 입력 버튼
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
                          String documentId = FirebaseFirestore.instance
                              .collection(TEAM5FIELD)
                              .doc()
                              .id;

                          try {
                            await FirebaseFirestore.instance
                                .collection(TEAM5FIELD)
                                .doc(documentId)
                                .set({
                              'carNumber': carNumber,
                              'enterName': '',
                              'name': '',
                              'createdAt': FieldValue.serverTimestamp(),
                              'location': 0,
                              'color': color,
                              'etc': '카케어차량',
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
                              'etc': '카케어차량',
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
                          '카케어',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(width: 10),

                    // 취소 버튼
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
                          String documentId = FirebaseFirestore.instance
                              .collection(TEAM5FIELD)
                              .doc()
                              .id;

                          try {
                            await FirebaseFirestore.instance
                                .collection(TEAM5FIELD)
                                .doc(documentId)
                                .set({
                              'carNumber': carNumber,
                              'enterName': '',
                              'name': '',
                              'createdAt': FieldValue.serverTimestamp(),
                              'location': 0,
                              'color': color,
                              'etc': '행사',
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
                              'etc': '행사',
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
                          '행사',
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
              'CX',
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
              'AE',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 25,
              ),
            ),
          ),
          Expanded(
            child: Text(
              'B벽',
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
              '기타',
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
  final String email;

  final Map<String, List<String>> domesticBrands;
  final Map<String, List<String>> importedFamousBrands;
  final Map<String, List<String>> otherBrands;

  _Lists({
    super.key,
    required this.name,
    required this.domesticBrands,
    required this.importedFamousBrands,
    required this.otherBrands,
    required this.email,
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
                location: TEAM5FIELD,
                reverse: 1,
                check: () {},
                fieldLocation: 1,
                domesticBrands: domesticBrands,
                importedFamousBrands: importedFamousBrands,
                otherBrands: otherBrands,
                email: email,
              ),
            ],
          ),
        ),
        Expanded(
          child: Column(
            children: [
              CarState(
                name: name,
                location: TEAM5FIELD,
                reverse: 1,
                check: () {},
                fieldLocation: 2,
                domesticBrands: domesticBrands,
                importedFamousBrands: importedFamousBrands,
                otherBrands: otherBrands,
                email: email,
              ),
            ],
          ),
        ),
        Expanded(
          child: Column(
            children: [
              CarState(
                name: name,
                location: TEAM5FIELD,
                reverse: 1,
                check: () {},
                fieldLocation: 3,
                domesticBrands: domesticBrands,
                importedFamousBrands: importedFamousBrands,
                otherBrands: otherBrands,
                email: email,
              ),
            ],
          ),
        ),
        Expanded(
          child: Column(
            children: [
              CarState(
                name: name,
                location: TEAM5FIELD,
                reverse: 1,
                check: () {},
                fieldLocation: 4,
                domesticBrands: domesticBrands,
                importedFamousBrands: importedFamousBrands,
                otherBrands: otherBrands,
                email: email,
              ),
            ],
          ),
        ),
        Expanded(
          child: Column(
            children: [
              CarState(
                name: name,
                location: TEAM5FIELD,
                reverse: 1,
                check: () {},
                fieldLocation: 5,
                domesticBrands: domesticBrands,
                importedFamousBrands: importedFamousBrands,
                otherBrands: otherBrands,
                email: email,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
