import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../data/models/product_model.dart';
import '../routes/app_routes.dart';
import '../utils/app_color.dart';
import '../utils/app_theme.dart';
import '../utils/app_helpers.dart';
import 'star_rating.dart';

enum FoodCardStyle { grid, horizontal, compact }

class FoodCard extends StatelessWidget {
  final ProductModel product;
  final FoodCardStyle? style;
  final VoidCallback? onAddToCart;
  final bool showAddButton;
  final bool isGridItem;
  final double? width;

  const FoodCard({
    super.key,
    required this.product,
    this.style,
    this.onAddToCart,
    this.showAddButton = true,
    this.isGridItem = false,
    this.width,
  });

  FoodCardStyle get _resolvedStyle {
    if (style != null) return style!;
    if (width != null) return FoodCardStyle.horizontal;
    if (isGridItem) return FoodCardStyle.grid;
    return FoodCardStyle.grid;
  }

  @override
  Widget build(BuildContext context) {
    switch (_resolvedStyle) {
      case FoodCardStyle.grid:
        return _GridCard(product: product, onAddToCart: onAddToCart, showAddButton: showAddButton);
      case FoodCardStyle.horizontal:
        return _HorizontalCard(product: product, onAddToCart: onAddToCart, showAddButton: showAddButton, fixedWidth: width);
      case FoodCardStyle.compact:
        return _CompactCard(product: product, onAddToCart: onAddToCart, showAddButton: showAddButton);
    }
  }
}

// ─── Shared cached image widget ───────────────────────────────────────────────

class _FoodImage extends StatelessWidget {
  final String url;
  final double height;
  final double? width;
  final BorderRadius borderRadius;

  const _FoodImage({
    required this.url,
    required this.height,
    this.width,
    required this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: borderRadius,
      child: Image.network(
        url,
        height: height,
        width: width ?? double.infinity,
        fit: BoxFit.cover,
        // Cache the image and fade it in smoothly
        frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
          if (wasSynchronouslyLoaded) return child;
          return AnimatedOpacity(
            opacity: frame == null ? 0 : 1,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
            child: child,
          );
        },
        errorBuilder: (_, __, ___) => Container(
          height: height,
          width: width ?? double.infinity,
          color: AppColors.primary.withOpacity(0.08),
          child: const Icon(Icons.fastfood_rounded, size: 40, color: AppColors.primary),
        ),
      ),
    );
  }
}

// ─── Grid Card ────────────────────────────────────────────────────────────────

class _GridCard extends StatelessWidget {
  final ProductModel product;
  final VoidCallback? onAddToCart;
  final bool showAddButton;

  const _GridCard({required this.product, this.onAddToCart, required this.showAddButton});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Get.toNamed(AppRoutes.productDetail, arguments: product),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surfaceDark,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 10, offset: const Offset(0, 4)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                _FoodImage(
                  url: product.imageUrl,
                  height: 130,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                ),
                if (product.isPopular)
                  Positioned(
                    top: 8, left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(color: AppColors.accent, borderRadius: BorderRadius.circular(8)),
                      child: const Text('🔥 Popular',
                          style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, fontFamily: 'Poppins', color: Colors.white)),
                    ),
                  ),
                if (!product.isAvailable)
                  Positioned.fill(
                    child: ClipRRect(
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                      child: Container(
                        color: Colors.black.withOpacity(0.4),
                        child: const Center(
                          child: Text('Unavailable',
                              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontFamily: 'Poppins')),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(product.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, fontFamily: 'Poppins', color: AppColors.primaryLight)),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      StarRating(rating: product.rating, size: 12),
                      const SizedBox(width: 4),
                      Text('${product.rating}',
                          style: const TextStyle(fontSize: 11, fontFamily: 'Poppins', color: AppColors.textPrimaryLight)),
                      const SizedBox(width: 4),
                      Text('· ${product.prepTimeMinutes} min',
                          style: const TextStyle(fontSize: 11, fontFamily: 'Poppins', color: AppColors.textSecondaryDark)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(AppHelpers.formatCurrency(product.price),
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, fontFamily: 'Poppins', color: AppColors.primary)),
                      if (showAddButton && product.isAvailable)
                        _AddButton(onTap: onAddToCart),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Horizontal Card ──────────────────────────────────────────────────────────

class _HorizontalCard extends StatelessWidget {
  final ProductModel product;
  final VoidCallback? onAddToCart;
  final bool showAddButton;
  final double? fixedWidth;

  const _HorizontalCard({required this.product, this.onAddToCart, required this.showAddButton, this.fixedWidth});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Get.toNamed(AppRoutes.productDetail, arguments: product),
      child: Container(
        width: fixedWidth ?? 200,
        decoration: BoxDecoration(
          color: AppColors.surfaceDark,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 10, offset: const Offset(0, 4)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                _FoodImage(
                  url: product.imageUrl,
                  height: 120,
                  width: fixedWidth ?? 200,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                ),
                if (product.discountPercent > 0)
                  Positioned(
                    top: 8, right: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                      decoration: BoxDecoration(color: AppColors.error, borderRadius: BorderRadius.circular(6)),
                      child: Text('-${product.discountPercent}%',
                          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, fontFamily: 'Poppins', color: Colors.white)),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(product.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, fontFamily: 'Poppins', color: AppColors.primaryLight)),
                  const SizedBox(height: 3),
                  Text(product.restaurantName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 11, fontFamily: 'Poppins', color: AppColors.textSecondaryDark)),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(AppHelpers.formatCurrency(product.price),
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, fontFamily: 'Poppins', color: AppColors.primary)),
                      if (showAddButton && product.isAvailable)
                        _AddButton(onTap: onAddToCart),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Compact Card ─────────────────────────────────────────────────────────────

class _CompactCard extends StatelessWidget {
  final ProductModel product;
  final VoidCallback? onAddToCart;
  final bool showAddButton;

  const _CompactCard({required this.product, this.onAddToCart, required this.showAddButton});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Get.toNamed(AppRoutes.productDetail, arguments: product),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surfaceDark,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8, offset: const Offset(0, 2)),
          ],
        ),
        child: Row(
          children: [
            _FoodImage(
              url: product.imageUrl,
              height: 70,
              width: 70,
              borderRadius: BorderRadius.circular(10),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(product.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, fontFamily: 'Poppins', color: AppColors.primaryLight)),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      StarRating(rating: product.rating, size: 11),
                      const SizedBox(width: 4),
                      Text('${product.rating} · ${product.prepTimeMinutes} min',
                          style: const TextStyle(fontSize: 11, fontFamily: 'Poppins', color: AppColors.textSecondaryDark)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(AppHelpers.formatCurrency(product.price),
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, fontFamily: 'Poppins', color: AppColors.primary)),
                ],
              ),
            ),
            if (showAddButton && product.isAvailable)
              _AddButton(onTap: onAddToCart, outlined: true),
          ],
        ),
      ),
    );
  }
}

// ─── Reusable Add Button ──────────────────────────────────────────────────────

class _AddButton extends StatelessWidget {
  final VoidCallback? onTap;
  final bool outlined;

  const _AddButton({this.onTap, this.outlined = false});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: outlined ? 34 : 30,
        height: outlined ? 34 : 30,
        decoration: BoxDecoration(
          color: outlined ? AppColors.primary.withOpacity(0.1) : AppColors.primary,
          borderRadius: BorderRadius.circular(outlined ? 10 : 8),
        ),
        child: Icon(
          Icons.add_rounded,
          color: outlined ? AppColors.primary : Colors.white,
          size: outlined ? 22 : 20,
        ),
      ),
    );
  }
}
