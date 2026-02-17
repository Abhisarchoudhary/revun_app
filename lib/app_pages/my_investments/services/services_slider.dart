import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/extensions/screen_dimensions.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';

class ServiceSliderModel {
  final String imageUrl;
  final String text;
  final String subText;
  final String? badge;

  const ServiceSliderModel(this.imageUrl, this.text, this.subText, this.badge);
}

class ServicesSliderItem extends StatelessWidget {
  final ServiceSliderModel data;
  const ServicesSliderItem(this.data, {super.key});

  @override
  Widget build(BuildContext context) {
    var width = getScreenWidth() - 32;
    return Container(
      width: width,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(16)),
      child: Stack(
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(16),
            child: Image.asset(
              data.imageUrl,
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
            ),
          ),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.blackColor.withValues(alpha: 0.7),
                  AppColors.blackColor.withValues(alpha: 0.3),
                  AppColors.blackColor.withValues(alpha: 0.2),
                ],
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Spacer(),
                Text(
                  data.text,
                  style: AppTextStyleSU.semiBold20(AppColors.textWhiteColor),
                ),
                10.verticalSpace,
                Text(
                  data.subText,
                  style: AppTextStyleSU.regular14(AppColors.textWhiteColor),
                ),
              ],
            ),
          ),
          if (data.badge != null)
            Positioned(
              top: 16,
              right: 17,
              child: Container(
                alignment: Alignment.center,
                height: 25,
                padding:
                    const EdgeInsets.symmetric(horizontal: 9.95, vertical: 6),
                decoration: BoxDecoration(
                  color: data.badge == "Popular"
                      ? AppColors.chipBgColor
                  : AppColors.textWhiteColor,
                  borderRadius: BorderRadius.circular(12.5),
                ),
                child: Text(
                  data.badge!,
                  style: AppTextStyleSU.semiBold11(data.badge == "Popular"
                      ? AppColors.errorTextColor
                      : AppColors.blueSegment
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class ServicesSlider extends StatefulWidget {
  final int bannerChangeDuration;
  final List<ServiceSliderModel> data;

  const ServicesSlider(this.data, {this.bannerChangeDuration = 10, super.key});

  @override
  State<ServicesSlider> createState() => ServicesSliderState();
}

class ServicesSliderState extends State<ServicesSlider> {
  final PageController _controller = PageController();
  Timer? refreshBannerTimer;
  ValueNotifier<int> currentIndex = ValueNotifier(0);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _handleScrollTimer();
      }
    });
  }

  void _handleScrollTimer() {
    if (widget.data.length <= 1) {
      return;
    }

    refreshBannerTimer?.cancel();
    refreshBannerTimer = Timer.periodic(
      Duration(seconds: widget.bannerChangeDuration),
      (timer) {
        if (!mounted) return;
        final nextIndex = (currentIndex.value + 1) % widget.data.length;
        currentIndex.value = nextIndex;
        _controller.animateToPage(
          nextIndex,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeIn,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(16)),
      height: 160,
      child: Stack(
        children: [
          PageView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            pageSnapping: true,
            controller: _controller,
            scrollDirection: Axis.horizontal,
            itemBuilder: (_, index) {
              return ServicesSliderItem(widget.data[index]);
            },
            itemCount: widget.data.length,
            onPageChanged: _onPageChanged,
          ),
          _buildDot(),
        ],
      ),
    );
  }

  Positioned _buildDot() {
    return Positioned(
      bottom: 16,
      right: 16,
      child: ValueListenableBuilder<int>(
        valueListenable: currentIndex,
        builder: (_, value, __) {
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(
              widget.data.length,
              (dotIndex) => Container(
                height: 8,
                width: dotIndex == value ? 32 : 8,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(3.5),
                  color:
                      dotIndex == value
                          ? AppColors.textWhiteColor
                          : AppColors.textWhiteColor.withValues(alpha: 0.76),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _onPageChanged(index) {
    print("index : $index");
    currentIndex.value = index;
  }

  @override
  void dispose() {
    refreshBannerTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }
}
