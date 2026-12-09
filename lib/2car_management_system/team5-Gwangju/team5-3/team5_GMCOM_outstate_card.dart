import 'package:flutter/material.dart';

class Team5GmcomOutstateCard extends StatelessWidget {
  final String carNumber;
  final String brand;
  final String model;
  final String name;
  final int color;

  const Team5GmcomOutstateCard({
    super.key,
    required this.carNumber,
    required this.brand,
    required this.model,
    required this.name,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    // 화면 너비에 따른 카드 크기 계산
    final double cardWidth = MediaQuery.of(context).size.width / 4;

    // 글자 크기 자동 조절
    final double fontScale = (cardWidth / 90).clamp(0.85, 1.3);

    // 카드 내부 간격 자동 조절
    final double verticalGap = (cardWidth * 0.04).clamp(2.0, 4.0);

    // 픽업 여부
    final bool isPicked = name.isNotEmpty;

    // 회차 여부
    final bool isReturning = color == 4;

    // 상태별 색상
    final Color statusColor = isReturning
        ? Colors.green
        : isPicked
        ? const Color(0xFFFFFF00)
        : Colors.redAccent;

    // 상태별 문구
    // 차량 상태
    final String statusText = isReturning
        ? (isPicked ? '회차중' : '회차대기')
        : (isPicked ? '출차중' : '픽업대기');

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF151515),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: statusColor,
          width: 1,
        ),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: 5,
        vertical: 3,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // 차량번호: 상태별 색상
          Text(
            carNumber,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: statusColor,
              fontSize: 15 * fontScale,
              fontWeight: FontWeight.w800,
            ),
          ),

          SizedBox(height: verticalGap),

          Container(
            height: 1,
            color: const Color(0xFF333333),
          ),

          SizedBox(height: verticalGap),

          // 브랜드
          Text(
            brand,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: statusColor,
              fontSize: 12 * fontScale,
              fontWeight: FontWeight.w500,
            ),
          ),

          SizedBox(height: verticalGap),

          // 모델
          Text(
            model,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: statusColor,
              fontSize: 13 * fontScale,
              fontWeight: FontWeight.w600,
            ),
          ),

          SizedBox(height: verticalGap),

          // 차량 상태
          Text(
            statusText,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: statusColor,
              fontSize: 12 * fontScale,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}