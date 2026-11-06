import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../../core/theme/colors.dart';
import '../loading/foodx_skeleton.dart';

class FoodXImage extends StatelessWidget {
  final String imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final String fallbackUrl;
  final bool useGradientOverlay;
  final String? heroTag;

  const FoodXImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.fallbackUrl = '',
    this.useGradientOverlay = false,
    this.heroTag,
  });

  @override
  Widget build(BuildContext context) {
    Widget imageWidget = CachedNetworkImage(
      imageUrl: imageUrl.isNotEmpty ? imageUrl : fallbackUrl,
      width: width,
      height: height,
      fit: fit,
      placeholder: (context, url) => FoodXSkeleton(
        width: width ?? double.infinity,
        height: height ?? double.infinity,
        borderRadius: borderRadius?.topLeft.x ?? 0,
      ),
      errorWidget: (context, url, error) {
        if (fallbackUrl.isNotEmpty) {
          return CachedNetworkImage(
            imageUrl: fallbackUrl,
            width: width,
            height: height,
            fit: fit,
            errorWidget: (context, url, error) => Container(
              width: width,
              height: height,
              color: FoodXColors.cloud,
              child: const Center(
                child: Icon(
                  Icons.image_not_supported,
                  color: FoodXColors.textSecondary,
                ),
              ),
            ),
          );
        } else {
          return Container(
            width: width,
            height: height,
            color: FoodXColors.cloud,
            child: const Center(
              child: Icon(
                Icons.image_not_supported,
                color: FoodXColors.textSecondary,
              ),
            ),
          );
        }
      },
    );

    if (heroTag != null && heroTag!.isNotEmpty) {
      imageWidget = Hero(
        tag: heroTag!,
        flightShuttleBuilder:
            (
              BuildContext flightContext,
              Animation<double> animation,
              HeroFlightDirection flightDirection,
              BuildContext fromHeroContext,
              BuildContext toHeroContext,
            ) {
              return AnimatedBuilder(
                animation: animation,
                builder: (context, child) {
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(
                      Tween<double>(
                        begin: 18.0,
                        end: 32.0,
                      ).evaluate(animation), // Adjust as needed
                    ),
                    child: toHeroContext.widget,
                  );
                },
              );
            },
        child: imageWidget,
      );
    }

    if (useGradientOverlay) {
      imageWidget = Stack(
        fit: StackFit.passthrough,
        children: [
          imageWidget,
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withAlpha(0),
                    Colors.black.withAlpha(50),
                    Colors.black.withAlpha(160),
                  ],
                  stops: const [0.5, 0.8, 1.0],
                ),
              ),
            ),
          ),
        ],
      );
    }

    if (borderRadius != null) {
      return ClipRRect(borderRadius: borderRadius!, child: imageWidget);
    }

    return imageWidget;
  }
}
