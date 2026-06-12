import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/models/settings/notification.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class GenericSelectionScreen extends StatefulWidget {
  final String pageTitle;
  final List<SelectionOption> options;
  final String initialSelectionId;
  final String? headingText;
  final Function(String) onSelectionChanged;

  const GenericSelectionScreen({
    super.key,
    required this.pageTitle,
    required this.options,
    required this.initialSelectionId,
    this.headingText,
    required this.onSelectionChanged,
  });

  @override
  State<GenericSelectionScreen> createState() => _GenericSelectionScreenState();
}

class _GenericSelectionScreenState extends State<GenericSelectionScreen> {
  late String _selectedId;

  @override
  void initState() {
    super.initState();
    _selectedId = widget.initialSelectionId;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: widget.pageTitle),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.headingText != null) ...[
              20.verticalSpace,
              Text(
                widget.headingText ?? '',
                style: AppTextStyleSU.regular14(AppColors.subTextColor2).copyWith(height: 1.4),
              ),
              30.verticalSpace,
            ],
            ListView.separated(
              itemCount: widget.options.length,
              separatorBuilder: (context, index) => SizedBox(height: 32.h),
              shrinkWrap: true,
              itemBuilder: (context, index) {
                final option = widget.options[index];
                final isSelected = _selectedId == option.id;

                return InkWell(
                  onTap: () {
                    setState(() {
                      _selectedId = option.id;
                    });
                    widget.onSelectionChanged(option.id);
                  },
                  overlayColor: WidgetStateProperty.all(Colors.transparent),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Text Section
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            RichText(
                              text: TextSpan(
                                style: AppTextStyleSU.regular18(
                                  AppColors.primaryColor,
                                ),
                                children: [
                                  TextSpan(text: option.title.split("(")[0]),
                                  TextSpan(
                                    text:
                                        option.title.contains("(default)")
                                            ? AppLocalizations.of(
                                              context,
                                            ).privacySelectionDefaultLabel
                                            : "",
                                    style: AppTextStyleSU.regular14(
                                      AppColors.subTextColor2,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            // Text(
                            //   option.title,
                            //   style: AppTextStyleSU.regular18(
                            //     AppColors.primaryColor,
                            //   ),
                            // ),
                            if (option.subtitle.isNotEmpty) ...[
                              8.verticalSpace,
                              Text(
                                option.subtitle,
                                style: AppTextStyleSU.regular14(
                                  AppColors.subTextColor2,
                                ).copyWith(height: 1.4),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),

                      // Custom Radio Button
                      Container(
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color:
                                isSelected
                                    ? AppColors.primaryColor
                                    : AppColors.subTextColor2,
                            width: 1.5,
                          ),
                        ),
                        padding: const EdgeInsets.all(3),
                        child:
                            isSelected
                                ? Container(
                                  decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: AppColors.primaryColor,
                                  ),
                                )
                                : null,
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
