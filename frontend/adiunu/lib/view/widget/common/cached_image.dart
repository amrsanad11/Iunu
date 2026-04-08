import 'package:cached_network_image/cached_network_image.dart';
import 'package:adiunu/core/theme/app_colors.dart';
import 'package:adiunu/view/widget/common/shimmer_loading.dart';
import 'package:flutter/material.dart';

class CachedImage extends StatelessWidget {
  final String imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;

  const CachedImage({
    Key? key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // ✓ Validate URL
    if (imageUrl.isEmpty || !_isValidUrl(imageUrl)) {
      return _buildErrorWidget();
    }

    return ClipRRect(
      borderRadius: borderRadius ?? BorderRadius.zero,
      child: CachedNetworkImage(
        imageUrl: imageUrl,
        width: width,
        height: height,
        fit: fit,
        fadeInDuration: const Duration(milliseconds: 200),
        fadeOutDuration: const Duration(milliseconds: 200),
        httpHeaders: {
          'Accept': 'image/*,*/*',
          'Accept-Encoding': 'gzip, deflate, br',
        },
        placeholder: (context, url) => Container(
          width: width,
          height: height,
          color: AppColors.background,
          child: ShimmerLoading(
            width: width ?? double.infinity,
            height: height ?? 100,
            borderRadius: borderRadius,
          ),
        ),
        errorWidget: (context, url, error) => _buildErrorWidget(),
        cacheManager: null,
      ),
    );
  }

  Widget _buildErrorWidget() {
    return Container(
      width: width,
      height: height,
      color: AppColors.background,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.broken_image_outlined,
            color: AppColors.textSecondary,
            size: 40,
          ),
          const SizedBox(height: 8),
          Text(
            'Failed to load image',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  bool _isValidUrl(String url) {
    try {
      Uri.parse(url);
      return url.startsWith('http://') || url.startsWith('https://');
    } catch (_) {
      return false;
    }
  }
}

class CachedCircleAvatar extends StatelessWidget {
  final String imageUrl;
  final double radius;

  const CachedCircleAvatar({
    Key? key,
    required this.imageUrl,
    this.radius = 40,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (imageUrl.isEmpty) {
      return CircleAvatar(
        radius: radius,
        backgroundColor: AppColors.background,
        child: Icon(
          Icons.person,
          color: AppColors.textSecondary,
          size: radius,
        ),
      );
    }

    return CachedNetworkImage(
      imageUrl: imageUrl,
      imageBuilder: (context, imageProvider) => CircleAvatar(
        radius: radius,
        backgroundImage: imageProvider,
      ),
      placeholder: (context, url) => CircleAvatar(
        radius: radius,
        backgroundColor: AppColors.background,
        child: ShimmerLoading(
          width: radius * 2,
          height: radius * 2,
          borderRadius: BorderRadius.circular(radius),
        ),
      ),
      errorWidget: (context, url, error) => CircleAvatar(
        radius: radius,
        backgroundColor: AppColors.background,
        child: Icon(
          Icons.person,
          color: AppColors.textSecondary,
          size: radius,
        ),
      ),
    );
  }
}
