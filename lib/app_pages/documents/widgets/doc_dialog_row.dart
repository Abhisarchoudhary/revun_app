part of '../documents_view.dart';

class DocumentDialogRow extends StatelessWidget {
  const DocumentDialogRow({
    super.key,
    this.title,
    this.titleStyle,
    required this.status,
    required this.onTap,
    required this.isReplacement,
    this.onInfoTap,
    this.titleWidget,
  }) : assert(
         title != null || titleWidget != null,
         'Either title or titleWidget must be provided',
       );
  final String? title;
  final Widget? titleWidget;
  final TextStyle? titleStyle;
  final DocumentStatus status;
  final VoidCallback onTap;
  final VoidCallback? onInfoTap;
  final bool isReplacement;

  @override
  Widget build(BuildContext context) {
    return Row(
      // mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Row(
            children: [
              if (onInfoTap == null)
                Expanded(
                  child:
                      titleWidget ??
                      Text(
                        title!,
                        overflow: TextOverflow.ellipsis,
                        style:
                            titleStyle ??
                            AppTextStyleSU.regular16(AppColors.primaryText),
                      ),
                ),
              if (onInfoTap != null)
                Text(
                  title!,
                  overflow: TextOverflow.ellipsis,
                  style:
                      titleStyle ??
                      AppTextStyleSU.regular16(AppColors.primaryText),
                ),
              8.horizontalSpace,
              if (onInfoTap != null)
                InkWell(
                  onTap: onInfoTap,
                  child: Container(
                    height: 16.h,
                    width: 16.w,
                    child: SvgIcon(assetPath: ImagePath.infoIcon),
                  ),
                ),
            ],
          ),
        ),
        Row(
          children: [
            Text(
              status.name,
              style: AppTextStyleSU.regular12(
                status.color,
              ).copyWith(fontStyle: FontStyle.italic),
            ),
            12.horizontalSpace,
            InkWell(
              onTap: onTap,
              child: SvgIcon(
                assetPath:
                    isReplacement
                        ? ImagePath.replaceIcon
                        : ImagePath.uploadDocIcon,
                height: 40.h,
                width: 40.w,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
