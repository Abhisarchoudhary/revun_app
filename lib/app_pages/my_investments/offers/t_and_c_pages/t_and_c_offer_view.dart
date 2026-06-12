import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class TAndCOfferView extends StatefulWidget {
  final String title;
  final MaterialPageRoute? then;
  final String submitText;

  const TAndCOfferView(this.title, this.submitText, {this.then, super.key});

  static MaterialPageRoute route(
    String title, {
    MaterialPageRoute? then,
    required String submitText,
  }) => MaterialPageRoute(
    builder: (ctx) => TAndCOfferView(title, submitText, then: then),
    settings: RouteSettings(name: "/t_and_c_view"),
  );

  @override
  State<TAndCOfferView> createState() => _TAndCOfferViewState();
}

class _TAndCOfferViewState extends State<TAndCOfferView> {
  bool _isExpanded = false;
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).offerTermsAndConditionsTitle,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              controller: _scrollController,
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Column(
                children: [
                  8.verticalSpace,
                  // Content Container
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 16.h,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(
                        color: const Color(0xFFF3F4F6),
                        width: 1.5,
                      ),
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        _isExpanded
                            ? _buildTermsContent()
                            : Container(
                              constraints: BoxConstraints(maxHeight: 540.h),
                              child: ClipRect(
                                child: OverflowBox(
                                  minHeight: 0,
                                  maxHeight: double.infinity,
                                  alignment: Alignment.topCenter,
                                  child: _buildTermsContent(),
                                ),
                              ),
                            ),
                        // Button
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              _isExpanded = !_isExpanded;
                              if (!_isExpanded) {
                                _scrollController.animateTo(
                                  0,
                                  duration: const Duration(milliseconds: 300),
                                  curve: Curves.easeInOut,
                                );
                              }
                            });
                          },
                          child: Container(
                            width: double.infinity,
                            padding: EdgeInsets.only(top: 16.h),
                            color: Colors.white,
                            alignment: Alignment.center,
                            child: Text(
                              _isExpanded
                                  ? AppLocalizations.of(context).offerTermsShowLess
                                  : AppLocalizations.of(context).offerTermsShowMore,
                              style: AppTextStyleSU.semiBold16(
                                AppColors.primaryColor,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Bottom Section
          Container(
            padding: EdgeInsets.all(16.w),
            decoration: const BoxDecoration(
              color: Colors.white,
              // border: Border(top: BorderSide(color: Color(0xFFF3F4F6))),
            ),
            child: Column(
              children: [
                12.verticalSpace,
                AppCommonButtonContainer(
                  text: widget.submitText,
                  width: double.infinity,
                  height: 50.h,
                  onPressed: () {
                    if (widget.then != null) {
                      Navigator.of(context).push(widget.then!);
                    }
                  },
                  borderRadius: BorderRadius.circular(16.r),
                  borderColor: Colors.transparent,
                  backgroundColor: AppColors.primaryColor,
                  textColor: Colors.white,
                ),
                12.verticalSpace,
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(String title, String content) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: AppTextStyleSU.semiBold18(AppColors.primaryColor)),
        8.verticalSpace,
        Text(
          content,
          style: AppTextStyleSU.regular16(
            AppColors.primaryColor,
            textHeight: 1.4,
          ),
          textAlign: TextAlign.left,
        ),
        16.verticalSpace,
      ],
    );
  }

  Widget _buildTermsContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.title,
          style: AppTextStyleSU.semiBold18(const Color(0xFF005CE6)),
        ),
        16.verticalSpace,
        _buildSection(
          AppLocalizations.of(context).offerTermsSection1Title,
          AppLocalizations.of(context).offerTermsSection1Content,
        ),
        _buildSection(
          AppLocalizations.of(context).offerTermsSection2Title,
          AppLocalizations.of(context).offerTermsSection2Content,
        ),
        _buildSection(
          AppLocalizations.of(context).offerTermsSection3Title,
          AppLocalizations.of(context).offerTermsSection3Content,
        ),
        _buildSection(
          AppLocalizations.of(context).offerTermsSection4Title,
          AppLocalizations.of(context).offerTermsSection4Content,
        ),
        _buildSection(
          AppLocalizations.of(context).offerTermsSection5Title,
          AppLocalizations.of(context).offerTermsSection5Content,
        ),
        _buildSection(
          AppLocalizations.of(context).offerTermsSection6Title,
          AppLocalizations.of(context).offerTermsSection6Content,
        ),
        _buildSection(
          AppLocalizations.of(context).offerTermsSection7Title,
          AppLocalizations.of(context).offerTermsSection7Content,
        ),
        _buildSection(
          AppLocalizations.of(context).offerTermsSection8Title,
          AppLocalizations.of(context).offerTermsSection8Content,
        ),
        _buildSection(
          AppLocalizations.of(context).offerTermsSection9Title,
          AppLocalizations.of(context).offerTermsSection9Content,
        ),
        _buildSection(
          AppLocalizations.of(context).offerTermsSection10Title,
          AppLocalizations.of(context).offerTermsSection10Content,
        ),
        40.verticalSpace,
      ],
    );
  }
}
