part of '../add_property/what_kind_of_property_page.dart';

class PropertyTileWithImage extends StatelessWidget {
  const PropertyTileWithImage({
    super.key,
    required this.isSelected,
    required this.onTap,
    required this.imagePath,
    required this.title,
    required this.height,
  });

  final bool isSelected;
  final VoidCallback onTap;
  final String imagePath;
  final String title;
  final double height;
  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        height: height,
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppColors.textWhiteColor,
          border: Border.all(
            color: isSelected ? AppColors.primaryColor : Colors.transparent,
            width: 1.5.w,
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Stack(
          children: [
            Padding(
              padding: isSelected ? EdgeInsets.all(2.5.w) : EdgeInsets.zero,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(isSelected ? 13 : 16),
                child: Image(
                  width: double.infinity,
                  height: height,
                  image: AssetImage(imagePath),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.all(10.0),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        height: 20.h,
                        width: 20.w,
                        decoration: BoxDecoration(shape: BoxShape.circle),
                      ).blurred(
                        blurColor: AppColors.primaryText,
                        colorOpacity: 0.24,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      Container(
                        height: 17.5.h,
                        width: 17.5.w,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.textWhiteColor,
                            width: 1.5.w,
                          ),
                        ),
                      ),
                      Container(
                        height: 10.h,
                        width: 10.w,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color:
                              isSelected
                                  ? AppColors.primaryColor
                                  : Colors.transparent,
                        ),
                      ),
                    ],
                  ),
                ),
                Stack(
                  children: [
                    SizedBox(width: double.infinity, height: 44.h).blurred(
                      blurColor: AppColors.primaryText,
                      colorOpacity: 0.32,
                      borderRadius: BorderRadius.only(
                        bottomLeft: Radius.circular(16),
                        bottomRight: Radius.circular(16),
                      ),
                    ),
                    Container(
                      height: 44.h,
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            title,
                            style: AppTextStyleSU.semiBold18(
                              AppColors.textWhiteColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
