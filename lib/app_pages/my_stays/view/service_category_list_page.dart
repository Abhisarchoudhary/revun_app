import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/my_stays/view/service_type_list_view.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/constants.dart';

class ServiceCategoryListPage extends StatelessWidget {
  const ServiceCategoryListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: AppLocalizations.of(context).myStaysService),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            24.verticalSpace,
            Text(AppLocalizations.of(context).myStaysServicesCategories,style: AppTextStyleSU.semiBold24(AppColors.primaryText),),
            16.verticalSpace,
            Expanded(
              child: ListView.separated(
                padding: EdgeInsets.only(bottom: 24),
                  itemBuilder: (context, index) {
                return InkWell(
                  onTap: () {
                    Navigator.push(context, MaterialPageRoute(builder: (context) => ServiceTypeListView(),));
                  },
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16.r),
                    child: Stack(
                      alignment: Alignment.bottomCenter,
                      children: [
                        Image.asset(serviceList[index]['image'],height: 160.h,fit: BoxFit.cover,),
                        Container(
                          height: 160.h,
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.25), // WCAG friendly
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0,vertical: 12),
                          child: Row(
                            children: [
                              Expanded(child: Text(serviceList[index]['title'],style: AppTextStyleSU.semiBold20(AppColors.textWhiteColor),)),
                              ...List.generate(4, (index) {
                                return Container(
                                  height: 8.h,
                                  width:index == 0 ? 32.w : 8.w,
                                  margin: EdgeInsets.only(right: 6),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(50),
                                    color: index == 0 ? Colors.white : Colors.white24
                                  ),
                                );
                              },)
                            ],
                          ),
                        )
                      ],
                    ),
                  ),
                );
              }, separatorBuilder: (context, index) => 16.verticalSpace, itemCount: serviceList.length),
            ),
          ],
        ),
      ),
    );
  }
}
