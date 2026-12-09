import 'package:flutter/material.dart';

class Team5GmcomSearchCard extends StatelessWidget {
  final String carNumber;
  final String carModel;
  final String carBrand;
  final String name;
  final int color;
  final VoidCallback onOut;
  final VoidCallback returnCar;

  const Team5GmcomSearchCard({
    super.key,
    required this.carNumber,
    required this.carModel,
    required this.carBrand,
    required this.name,
    required this.color,
    required this.onOut,
    required this.returnCar,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 6,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 13,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFF333333), // 카드 개별 배경
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: const Color(0xFF555555),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          // 차량 정보
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // 브랜드
                Text(
                  carBrand,

                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),

                const SizedBox(height: 3),

                // 모델
                Text(
                  carModel,

                  style: const TextStyle(
                    color: Color(0xFFC6A667),
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),



                const SizedBox(height: 1),

                // 차량번호
                Text(
                  carNumber,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 23,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.2,
                  ),
                ),

              ],
            ),
          ),

          const SizedBox(width: 12),

          // 회차 버튼
          SizedBox(
            height: 73,
            child: ElevatedButton(
              onPressed: returnCar,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                disabledBackgroundColor: Colors.green,
                foregroundColor: Colors.white,
                disabledForegroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 18),
                minimumSize: const Size(0, 48),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text(
                '회차',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),

          const SizedBox(width: 8),

          // 출차 버튼
          SizedBox(
            height: 73,
            child: ElevatedButton(
              onPressed: onOut,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 18),
                minimumSize: const Size(0, 48),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text(
                '출차',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}