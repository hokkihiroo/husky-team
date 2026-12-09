import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:team_husky/2car_management_system/team5-Gwangju/team5-3/team5_GMCOM_search_card.dart';
import 'package:team_husky/2car_management_system/team5-Gwangju/team5_adress.dart';

class Team5GmcomSearch extends StatefulWidget {
  final double width;

  const Team5GmcomSearch({
    super.key,
    required this.width,
  });

  @override
  State<Team5GmcomSearch> createState() => _Team5GmcomSearchState();
}

class _Team5GmcomSearchState extends State<Team5GmcomSearch> {
  // 검색 입력
  final TextEditingController searchController = TextEditingController();

  // 검색 포커스
  final FocusNode searchFocusNode = FocusNode();

  // 검색 결과
  List<QueryDocumentSnapshot> searchResults = [];

  // 검색 상태
  bool isSearching = false;

  // 검색 요청 순서
  int searchRequestId = 0;

  // 검색 실행
  Future<void> searchCar(String value) async {
    // 숫자 4자리가 아니면 검색하지 않음
    if (value.length != 4) {
      searchRequestId++;

      if (!mounted) return;

      setState(() {
        searchResults = [];
        isSearching = false;
      });

      return;
    }

    final int requestId = ++searchRequestId;

    setState(() {
      isSearching = true;
    });

    try {
      // Firestore 전체 차량 조회
      final snapshot =
          await FirebaseFirestore.instance.collection(TEAM5FIELD).get();

      if (!mounted || requestId != searchRequestId) return;

      // 차량번호 뒤 4자리 일치 + color == 1인 차량만 검색
      final results = snapshot.docs.where((doc) {
        final data = doc.data();

        final String carNumber = data['carNumber']?.toString() ?? '';

        final int color = int.tryParse(data['color']?.toString() ?? '') ?? 0;

        return carNumber.endsWith(value) && color == 1;
      }).toList();

      // 검색 결과 반영
      setState(() {
        searchResults = results;
        isSearching = false;
      });

// 동일한 차량번호가 2대 이상이면 팝업 표시
      final Map<String, int> carNumberCount = {};

      for (final doc in results) {
        final data = doc.data();
        final String carNumber = data['carNumber']?.toString() ?? '';

        carNumberCount[carNumber] = (carNumberCount[carNumber] ?? 0) + 1;
      }

      final hasDuplicate = carNumberCount.values.any((count) => count >= 2);

      if (hasDuplicate && mounted) {
        showDialog(
          context: context,
          builder: (context) {
            return AlertDialog(
              backgroundColor: const Color(0xFF222222),
              insetPadding: const EdgeInsets.symmetric(horizontal: 30),
              contentPadding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
              titlePadding: const EdgeInsets.fromLTRB(24, 28, 24, 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: const BorderSide(
                  color: Colors.white,
                  width: 1.5,
                ),
              ),
              title: const Text(
                '차량번호 중복 안내',
                style: TextStyle(
                  color: Color(0xFFFFC107),
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: const SizedBox(
                width: double.maxFinite,
                child: Text(
                  '같은 차번호가 두 개입니다.\n차량 모델을 확인해주세요.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    height: 1.8,
                  ),
                ),
              ),
              actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              actions: [
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: TextButton(
                    style: TextButton.styleFrom(
                      backgroundColor: const Color(0xFFFFC107),
                      foregroundColor: Colors.black,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(9),
                      ),
                    ),
                    onPressed: () => Navigator.pop(context),
                    child: const Text(
                      '확인',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        );
      }
    } catch (e) {
      if (!mounted || requestId != searchRequestId) return;

      setState(() {
        searchResults = [];
        isSearching = false;
      });

      debugPrint('차량 검색 오류: $e');
    }
  }


  // 검색 초기화 및 다음 검색 대기
  void resetSearch() {
    searchRequestId++;

    searchController.clear();

    setState(() {
      searchResults = [];
      isSearching = false;
    });

    // 검색창에 다시 포커스
    searchFocusNode.requestFocus();
  }

  // 출차 처리
  Future<void> outCar(String dataId) async {
    try {
      await FirebaseFirestore.instance
          .collection(TEAM5FIELD)
          .doc(dataId)
          .update({
        'color': 2,
        'option10': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      resetSearch();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.white,
          content: Text(
            '출차 처리되었습니다.',
            style: TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.bold,
            ),
          ),
          duration: Duration(seconds: 1),
        ),
      );
    } catch (e) {
      debugPrint('출차 오류: $e');
    }
  }

// 회차 처리
  Future<void> returnCar(String dataId) async {
    try {
      await FirebaseFirestore.instance
          .collection(TEAM5FIELD)
          .doc(dataId)
          .update({
        'color': 4,
        'option10': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      resetSearch();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.white,
          content: Text(
            '회차 처리되었습니다.',
            style: TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.bold,
            ),
          ),
          duration: Duration(seconds: 1),
        ),
      );
    } catch (e) {
      debugPrint('회차 오류: $e');
    }
  }



  @override
  void dispose() {
    searchController.dispose();
    searchFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isFourDigits = searchController.text.length == 4;

    return SizedBox(
      width: widget.width,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // =========================
          // 검색 입력창
          // =========================
          Container(
            height: 52,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: const Color(0xFF222222),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: searchFocusNode.hasFocus
                    ? const Color(0xFFFFC107)
                    : const Color(0xFF555555),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.search,
                  color: Colors.white70,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: searchController,
                    focusNode: searchFocusNode,
                    keyboardType: TextInputType.number,
                    maxLength: 4,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 3,
                    ),
                    onChanged: (value) {
                      setState(() {});

                      // 4자리 입력 시 즉시 검색
                      searchCar(value);
                    },
                    decoration: const InputDecoration(
                      hintText: '차량번호 4자리 입력하세요',
                      hintStyle: TextStyle(
                        color: Colors.white54,
                        fontSize: 14,
                        letterSpacing: 0,
                      ),
                      border: InputBorder.none,
                      counterText: '',
                    ),
                  ),
                ),
                Text(
                  '${searchController.text.length}/4',
                  style: const TextStyle(
                    color: Color(0xFFFFC107),
                    fontSize: 12,
                  ),
                ),
                if (searchController.text.isNotEmpty)
                  GestureDetector(
                    onTap: () {
                      searchController.clear();

                      searchRequestId++;

                      setState(() {
                        searchResults = [];
                        isSearching = false;
                      });

                      searchFocusNode.requestFocus();
                    },
                    child: const Padding(
                      padding: EdgeInsets.only(left: 8),
                      child: Icon(
                        Icons.close,
                        color: Colors.white54,
                        size: 19,
                      ),
                    ),
                  ),
              ],
            ),
          ),
// =========================
// 검색 결과
// =========================
          if (isFourDigits) ...[
            const SizedBox(height: 8),

            if (isSearching)
              const Padding(
                padding: EdgeInsets.all(20),
                child: Center(
                  child: CircularProgressIndicator(
                    color: Color(0xFFFFC107),
                  ),
                ),
              )
            else if (searchResults.isEmpty)
              const Padding(
                padding: EdgeInsets.all(20),
                child: Center(
                  child: Text(
                    '검색된 차량이 없습니다.',
                    style: TextStyle(
                      color: Colors.white54,
                      fontSize: 13,
                    ),
                  ),
                ),
              )
            else
              SizedBox(
                width: MediaQuery.of(context).size.width,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: searchResults.map((doc) {
                    final data = doc.data() as Map<String, dynamic>;

                    final String carNumber =
                        data['carNumber']?.toString() ?? '';

                    final String carModel =
                        data['carModel']?.toString() ?? '';

                    final String carBrand =
                        data['carBrand']?.toString() ?? '';

                    final String name =
                        data['name']?.toString() ?? '';

                    final int color =
                        int.tryParse(data['color']?.toString() ?? '') ?? 1;

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 1),
                      child: Team5GmcomSearchCard(
                        carNumber: carNumber,
                        carModel: carModel,
                        carBrand: carBrand,
                        name: name,
                        color: color,
                        onOut: () => outCar(doc.id),
                        returnCar: () => returnCar(doc.id),
                      ),
                    );
                  }).toList(),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
