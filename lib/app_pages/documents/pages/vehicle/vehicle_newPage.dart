import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:revun/app_pages/documents/cubit/documents_cubit.dart';
import 'package:revun/app_pages/documents/cubit/documents_state.dart';
import 'package:revun/app_pages/documents/pages/vehicle/vehicle_ids_dialog.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';

import '../../../../common_widget/app_loader.dart';
import '../../documents_view.dart';

class VehicleNewPageView extends StatefulWidget {
  const VehicleNewPageView({super.key});

  @override
  State<VehicleNewPageView> createState() => _VehicleNewPageViewState();
}

class _VehicleNewPageViewState extends State<VehicleNewPageView> {
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _initializeDocuments();
  }

  Future<void> _initializeDocuments() async {
    context.read<DocumentsCubit>().init();
    await context.read<DocumentsCubit>().loadDocumentsFromAPI(context);

    setState(() {
      _isLoading = false;
    });
  }

  void _openVehicleDialog(int index) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.5),
      builder: (context) {
        return VehicleSingleDialog(vehicleIndex: index);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: CommonAppbar(
          title: AppLocalizations.of(context).documentsOwnershipOf,
        ),
        body: Center(child: AppLoader()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Padding(
            padding: EdgeInsets.only(left: 4.0),
            child: SvgPicture.asset(
              ImagePath.backThemeIcon,
              height: 40.h,
              width: 40.w,
            ),
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        centerTitle: true,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              AppLocalizations.of(context).documentsOwnershipOf,
              style: AppTextStyleSU.semiBold16(AppColors.primaryText),
            ),
            SizedBox(width: 8),
            InkWell(
              onTap: () {
                context.read<DocumentsCubit>().openInfoVehicleIDsDialog(
                  context,
                );
              },
              child: SvgIcon(
                assetPath: ImagePath.infoIcon,
                height: 16.h,
                width: 16.w,
              ),
            ),
            SizedBox(width: 16),
          ],
        ),
      ),
      body: BlocBuilder<DocumentsCubit, DocumentsState>(
        builder: (context, state) {
          final vehicleDocsList = state.vehicleDocsList ?? [];

          if (vehicleDocsList.isEmpty) {
            return Center(
              child: Text(
                AppLocalizations.of(context).documentsNoVehiclesFound,
                style: AppTextStyleSU.regular16(AppColors.primaryText),
              ),
            );
          }

          return ListView.separated(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
            itemCount: vehicleDocsList.length,
            separatorBuilder: (context, index) => 16.verticalSpace,
            itemBuilder: (context, index) {
              final vehicle = vehicleDocsList[index];
              bool hasDocument =
                  vehicle.vehicleDoc != null && vehicle.vehicleDoc!.isNotEmpty;

              return DocRow2(
                totalSteps: 1,
                currentStep: hasDocument ? 1 : 0,
                status:
                    hasDocument
                        ? DocumentStatus.verified
                        : DocumentStatus.required,
                title:
                    "${vehicle.make ?? 'Vehicle'} - ${vehicle.numberPlate ?? ''}",
                onTileTap: () {
                  _openVehicleDialog(index);
                },
                onIconTap: () {
                  // Optional: open info dialog
                },
                info: false,
              );
            },
          );
        },
      ),
    );
  }
}
