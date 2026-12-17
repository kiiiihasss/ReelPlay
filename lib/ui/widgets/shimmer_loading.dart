import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../../core/theme/reelplay_theme.dart';

class HomeShimmerLoading extends StatelessWidget {
  const HomeShimmerLoading({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: ReelPlayTheme.surface,
      highlightColor: ReelPlayTheme.surfaceHighlight,
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 390,
              width: double.infinity,
              color: ReelPlayTheme.surfaceElevated,
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: List.generate(
                  4,
                  (_) => Container(
                    margin: const EdgeInsets.only(right: 10),
                    width: 84,
                    height: 34,
                    decoration: BoxDecoration(
                      color: ReelPlayTheme.surfaceElevated,
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            _sectionSkeleton(),
            const SizedBox(height: 24),
            _sectionSkeleton(),
          ],
        ),
      ),
    );
  }

  Widget _sectionSkeleton() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Container(
            width: 140,
            height: 20,
            decoration: BoxDecoration(
              color: ReelPlayTheme.surfaceElevated,
              borderRadius: BorderRadius.circular(6),
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 210,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: 4,
            itemBuilder: (_, _) => Container(
              width: 136,
              margin: const EdgeInsets.only(right: 12),
              decoration: BoxDecoration(
                color: ReelPlayTheme.surfaceElevated,
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
