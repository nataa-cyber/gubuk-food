import 'package:flutter/material.dart';
import 'app_colors.dart';

class FoodImages {
  // URLs for realistic Indonesian culinary photos matching mockup
  static const Map<String, String> dishImageUrls = {
    'ayam bakar sambal': 'https://images.unsplash.com/photo-1598515214211-89d3c73ae83b?auto=format&fit=crop&w=600&q=80',
    'ayam bakar madu': 'https://images.unsplash.com/photo-1598515214211-89d3c73ae83b?auto=format&fit=crop&w=600&q=80',
    'nasi goreng spesial': 'https://images.unsplash.com/photo-1603133872878-684f208fb84b?auto=format&fit=crop&w=600&q=80',
    'mie goreng kampung': 'https://images.unsplash.com/photo-1569718212165-3a8278d5f624?auto=format&fit=crop&w=600&q=80',
    'ayam geprek': 'https://images.unsplash.com/photo-1626082927389-6cd097cdc6ec?auto=format&fit=crop&w=600&q=80',
    'es teh lemon': 'https://images.unsplash.com/photo-1556679343-c7306c1976bc?auto=format&fit=crop&w=600&q=80',
    'es teh manis': 'https://images.unsplash.com/photo-1556679343-c7306c1976bc?auto=format&fit=crop&w=600&q=80',
    'es jeruk peras': 'https://images.unsplash.com/photo-1613478223719-2ab802602423?auto=format&fit=crop&w=600&q=80',
    'tempe mendoan': 'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?auto=format&fit=crop&w=600&q=80',
  };

  static const String heroBannerUrl = 'https://images.unsplash.com/photo-1598515214211-89d3c73ae83b?auto=format&fit=crop&w=700&q=80';

  static String getUrlForDish(String name) {
    final lower = name.toLowerCase().trim();
    for (final entry in dishImageUrls.entries) {
      if (lower.contains(entry.key) || entry.key.contains(lower)) {
        return entry.value;
      }
    }
    return heroBannerUrl;
  }

  static Widget buildImage(
    String? pathOrUrl, {
    double? width,
    double? height,
    BoxFit fit = BoxFit.cover,
    String? dishName,
  }) {
    String? effectiveUrl;

    if (dishName != null && dishName.isNotEmpty) {
      effectiveUrl = getUrlForDish(dishName);
    } else if (pathOrUrl != null && (pathOrUrl.startsWith('http://') || pathOrUrl.startsWith('https://'))) {
      effectiveUrl = pathOrUrl;
    } else {
      effectiveUrl = heroBannerUrl;
    }

    return Image.network(
      effectiveUrl,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (_, __, ___) => _fallbackLocal(width, height),
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return Container(
          width: width,
          height: height,
          color: AppColors.primarySoft,
          child: const Center(
            child: SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
            ),
          ),
        );
      },
    );
  }

  static Widget _fallbackLocal(double? width, double? height) {
    return Image.asset(
      'assets/images/ayam_bakar.jpg',
      width: width,
      height: height,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => Container(
        width: width,
        height: height,
        color: AppColors.primaryLight,
        child: const Icon(Icons.restaurant, color: AppColors.primary, size: 28),
      ),
    );
  }
}
