import 'package:flutter/material.dart';
import 'package:fooddelivery/utils/app_color.dart';
// import 'package:food_delivery_app/utils/app_color.dart';
import '../utils/app_theme.dart';

class StarRating extends StatelessWidget {
  final double rating;
  final double size;
  final int maxStars;
  final Color? activeColor;
  final Color? inactiveColor;
  final bool showValue;
  final bool interactive;
  final void Function(double)? onRatingChanged;

  const StarRating({
    super.key,
    required this.rating,
    this.size = 16,
    this.maxStars = 5,
    this.activeColor,
    this.inactiveColor,
    this.showValue = false,
    this.interactive = false,
    this.onRatingChanged,
  });

  @override
  Widget build(BuildContext context) {
    final active = activeColor ?? AppColors.accent;
    final inactive = inactiveColor ?? Colors.grey.shade300;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ...List.generate(maxStars, (index) {
          final starValue = index + 1;
          IconData icon;
          Color color;

          if (rating >= starValue) {
            icon = Icons.star_rounded;
            color = active;
          } else if (rating >= starValue - 0.5) {
            icon = Icons.star_half_rounded;
            color = active;
          } else {
            icon = Icons.star_rounded;
            color = inactive;
          }

          if (interactive) {
            return GestureDetector(
              onTap: () => onRatingChanged?.call(starValue.toDouble()),
              child: Icon(icon, size: size, color: color),
            );
          }

          return Icon(icon, size: size, color: color);
        }),
        if (showValue) ...[
          const SizedBox(width: 4),
          Text(
            rating.toStringAsFixed(1),
            style: TextStyle(
              fontSize: size * 0.85,
              fontWeight: FontWeight.w600,
              fontFamily: 'Poppins',
              color: AppColors.textSecondaryDark,
            ),
          ),
        ],
      ],
    );
  }
}

/// Compact rating badge
class RatingBadge extends StatelessWidget {
  final double rating;
  final int reviewCount;
  final bool showCount;

  const RatingBadge({
    super.key,
    required this.rating,
    this.reviewCount = 0,
    this.showCount = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.accent.withOpacity(0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.star_rounded, size: 14, color: AppColors.accent),
          const SizedBox(width: 4),
          Text(
            rating.toStringAsFixed(1),
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              fontFamily: 'Poppins',
              color: AppColors.primaryLight,
            ),
          ),
          if (showCount && reviewCount > 0) ...[
            const SizedBox(width: 3),
            Text(
              '($reviewCount)',
              style: const TextStyle(
                fontSize: 11,
                fontFamily: 'Poppins',
                color: AppColors.textSecondaryDark,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
