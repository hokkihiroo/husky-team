import 'package:flutter/material.dart';

class Team5OutcarCard extends StatelessWidget {
  final String myName;
  final String carNumber;
  final String name;
  final String option12;
  final String etc;
  final String dataAdress;
  final int location;
  final int color;
  final String dataId;
  final String movedLocation;
  final String wigetName;
  final int choolchaNum;
  final String email;

  // 상위 클래스에서 전달받는 기능
  final Future<void> Function() onPickup;
  final Future<void> Function() onReturn;
  final Future<void> Function() onOut;

  Team5OutcarCard({
    super.key,
    required this.carNumber,
    required this.name,
    required this.option12,
    required this.etc,
    required this.location,
    required this.dataId,
    required this.myName,
    required this.dataAdress,
    required this.movedLocation,
    required this.wigetName,
    required this.color,
    required this.choolchaNum,
    required this.email,

    // 상위 클래스 콜백
    required this.onPickup,
    required this.onReturn,
    required this.onOut,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 100,
      color: Colors.black,
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Text(
                choolchaNum.toString(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                ),
              ),
              Text(
                carNumber,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: color == 4
                      ? Colors.green
                      : (name.isNotEmpty ? Colors.yellow : Colors.red),
                ),
              ),
              Text(
                name.isNotEmpty
                    ? (color == 4
                    ? '회차중'
                    : (name.length == 2
                    ? '${name[0]}    ${name[1]}'
                    : name))
                    : '비었음',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: name.isNotEmpty
                      ? (color == 4 ? Colors.green : Colors.yellow)
                      : Colors.black,
                ),
              ),

              // 일반 사용자 픽업/취소 버튼
              email != 'gj@teamhusky.co.kr'
                  ? Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    onPressed: () async {
                      await onPickup();
                    },
                    child: const Text(
                      '픽업/취소',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                  ),
                ],
              )

              // 공식 계정: 회차완료 버튼
                  : color == 4
                  ? ElevatedButton(
                style: ElevatedButton.styleFrom(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 20),
                  backgroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                onPressed: () async {
                  await onReturn();
                },
                child: const Text(
                  '회차완료',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
              )

              // 공식 계정: 출차완료 버튼
                  : ElevatedButton(
                style: ElevatedButton.styleFrom(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 20),
                  backgroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                onPressed: () async {
                  await onOut();
                },
                child: const Text(
                  '출차완료',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
              ),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                etc,
                style: const TextStyle(
                  color: Colors.green,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          const Divider(
            color: Colors.white,
            thickness: 2.0,
          ),
        ],
      ),
    );
  }
}