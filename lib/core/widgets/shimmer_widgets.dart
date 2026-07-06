import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../constants/app_colors.dart';
import '../constants/app_sizes.dart';

/// Shimmer placeholder for horizontal place cards.
class PlaceCardShimmer extends StatelessWidget {
  const PlaceCardShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.shimmerBase,
      highlightColor: AppColors.shimmerHighlight,
      child: Container(
        width: AppSizes.carouselItemWidth,
        margin: const EdgeInsets.only(right: AppSizes.md),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 140,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppSizes.radiusMd),
              ),
            ),
            const SizedBox(height: AppSizes.sm),
            Container(
              height: 16,
              width: 160,
              margin: const EdgeInsets.symmetric(horizontal: AppSizes.sm),
              color: Colors.white,
            ),
            const SizedBox(height: AppSizes.sm),
            Container(
              height: 12,
              width: 100,
              margin: const EdgeInsets.only(
                left: AppSizes.sm,
                bottom: AppSizes.sm,
              ),
              color: Colors.white,
            ),
          ],
        ),
      ),
    );
  }
}

/// Horizontal list of shimmer place cards.
class PlaceCarouselShimmer extends StatelessWidget {
  const PlaceCarouselShimmer({super.key, this.itemCount = 3});

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: AppSizes.cardHeight,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSizes.md),
        itemCount: itemCount,
        itemBuilder: (_, __) => const PlaceCardShimmer(),
      ),
    );
  }
}
