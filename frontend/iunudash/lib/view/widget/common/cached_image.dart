import 'package:cached_network_image/cached_network_image.dart';
import 'package:iunudash/core/theme/app_colors.dart';
import 'package:iunudash/view/widget/common/shimmer_loading.dart';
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
    return ClipRRect(
      borderRadius: borderRadius ?? BorderRadius.zero,
      child: CachedNetworkImage(
        imageUrl: imageUrl,
        width: width,
        height: height,
        fit: fit,
        placeholder: (context, url) => ShimmerLoading(
          width: width ?? double.infinity,
          height: height ?? 100,
          borderRadius: borderRadius,
        ),
        errorWidget: (context, url, error) => Container(
          width: width,
          height: height,
          color: AppColors.background,
          child: Icon(
            Icons.broken_image,
            color: AppColors.textSecondary,
            size: 40,
          ),
        ),
      ),
    );
  }
}

class CachedCircleAvatar extends StatelessWidget {
  final String imageUrl;
  final double radius;

  const CachedCircleAvatar({Key? key, required this.imageUrl, this.radius = 40})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    return CachedNetworkImage(
      imageUrl: imageUrl,
      imageBuilder: (context, imageProvider) =>
          CircleAvatar(radius: radius, backgroundImage: imageProvider),
      placeholder: (context, url) => CircleAvatar(
        radius: radius,
        child: ShimmerLoading(
          width: radius * 2,
          height: radius * 2,
          borderRadius: BorderRadius.circular(radius),
        ),
      ),
      errorWidget: (context, url, error) => CircleAvatar(
        radius: radius,
        backgroundColor: AppColors.background,
        child: Icon(Icons.person, color: AppColors.textSecondary, size: radius),
      ),
    );
  }
}
