import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../team5_adress.dart';
import 'team5_gmcom_outstate_card.dart';

class Team5GmcomOutstate extends StatelessWidget {
  const Team5GmcomOutstate({super.key});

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

        if (snapshot.hasError) {
          return const SizedBox.shrink();
        }

        final docs = snapshot.data?.docs ?? [];

        // 출차 대상 데이터만 필터링
        final filteredDocs = docs
            .where((doc) =>
        doc['color'] == 2 || doc['color'] == 4)
            .toList();

        // 4열 Grid
        return LayoutBuilder(
          builder: (context, constraints) {
            const int columns = 4;
            const double spacing = 8;

            final double cardWidth =
                (constraints.maxWidth - spacing * (columns - 1)) / columns;

            // 카드 너비에 비례해서 높이 계산
            final double cardHeight = cardWidth * 1.25;

            return GridView.builder(
              padding: const EdgeInsets.symmetric(
                horizontal: 12, // 좌우 벽과 간격
                vertical: 8,    // 위아래 간격
              ),
              shrinkWrap: false,
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: filteredDocs.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns,
                crossAxisSpacing: spacing,
                mainAxisSpacing: spacing,
                mainAxisExtent: cardHeight,
              ),
              itemBuilder: (context, index) {
                final data = filteredDocs[index].data();

                return Team5GmcomOutstateCard(
                  carNumber: data['carNumber'] ?? '',
                  brand: data['carBrand'] ?? '',
                  model: data['carModel'] ?? '',
                  name: data['name'] ?? '',
                  color: data['color'] ?? 1,
                );
              },
            );
          },
        );
      },
    );
  }
}