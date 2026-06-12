import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/app_pages/auth/cubit/auth_cubit.dart';
import 'package:revun/app_pages/invite_tenant/cubit/add_occupant_cubit.dart';
import 'package:revun/app_pages/invite_tenant/cubit/add_occupant_state.dart';
import 'package:revun/app_pages/personal_information/personal_information_view.dart';
import 'package:revun/common_widget/app_dialog_loader.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/models/tenant_search/tenant_search_response.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/navigation.dart';

class AddExistingView extends StatelessWidget {
  /// The reserve this occupant is being added to (sent as `tenant_stay_id`).
  final String? tenantStayId;

  const AddExistingView({super.key, this.tenantStayId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AddOccupantCubit(),
      child: _AddExistingBody(tenantStayId: tenantStayId),
    );
  }
}

class _AddExistingBody extends StatefulWidget {
  final String? tenantStayId;

  const _AddExistingBody({this.tenantStayId});

  @override
  State<_AddExistingBody> createState() => _AddExistingBodyState();
}

class _AddExistingBodyState extends State<_AddExistingBody> {
  final TextEditingController emailController = TextEditingController();
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    emailController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      context.read<AddOccupantCubit>().search(value);
    });
  }

  Future<void> _addOccupant(TenantSearchItem user) async {
    AppDialogLoader.show();
    final success = await context.read<AddOccupantCubit>().addOccupant(
          occupantId: user.id,
          tenantId: context.read<AuthCubit>().state.userData?.id,
          tenantStayId: widget.tenantStayId,
        );
    await AppDialogLoader.hide();

    if (success && mounted) {
      Navigator.pop(context, {
        "name": user.displayName,
        "occupantId": user.id,
        "isCompleted": true,
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).inviteTenantAddOccupant,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            32.verticalSpace,
            RichText(
              text: TextSpan(
                text: AppLocalizations.of(context).inviteTenantSearchForExisting,
                style: AppTextStyleSU.semiBold24(AppColors.primaryText),
                children: [
                  TextSpan(
                    text: AppLocalizations.of(context).inviteTenantUser,
                    style: AppTextStyleSU.semiBold24(AppColors.blueSegment),
                  ),
                ],
              ),
            ),
            24.verticalSpace,
            Text(
              AppLocalizations.of(context).inviteTenantFindExistingOccupant,
              style: AppTextStyleSU.regular16(AppColors.secondaryText),
            ),
            24.verticalSpace,
            MyAccountTextField(
              controller: emailController,
              labelText: AppLocalizations.of(context).inviteTenantEmailOrPhone,
              textCapitalization: TextCapitalization.words,
              labelTextSize: 16.sp,
              textInputAction: TextInputAction.search,
              onChanged: _onSearchChanged,
            ),
            16.verticalSpace,
            GestureDetector(
              onTap: () {
                NavigationService.navigateTo(AppRoutes.occupantScanQrView);
              },
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SvgPicture.string('''<svg width="32" height="32" viewBox="0 0 32 32" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M9.33333 15.9974H16V22.6641M4.01333 15.9974H4M10.68 22.6641H10.6667M16.0133 27.9974H16M28.0133 15.9974H28M4 22.6641H6M20.6667 15.9974H23.3333M4 27.9974H10.6667M16 2.66406V10.6641M23.4667 27.9974H25.8667C26.6134 27.9974 26.9868 27.9974 27.272 27.8521C27.5229 27.7242 27.7268 27.5203 27.8547 27.2694C28 26.9842 28 26.6108 28 25.8641V23.4641C28 22.7173 28 22.344 27.8547 22.0587C27.7268 21.8079 27.5229 21.6039 27.272 21.4761C26.9868 21.3307 26.6134 21.3307 25.8667 21.3307H23.4667C22.7199 21.3307 22.3466 21.3307 22.0613 21.4761C21.8105 21.6039 21.6065 21.8079 21.4787 22.0587C21.3333 22.344 21.3333 22.7173 21.3333 23.4641V25.8641C21.3333 26.6108 21.3333 26.9842 21.4787 27.2694C21.6065 27.5203 21.8105 27.7242 22.0613 27.8521C22.3466 27.9974 22.7199 27.9974 23.4667 27.9974ZM23.4667 10.6641H25.8667C26.6134 10.6641 26.9868 10.6641 27.272 10.5187C27.5229 10.3909 27.7268 10.1869 27.8547 9.93605C28 9.65083 28 9.27747 28 8.53073V6.13073C28 5.38399 28 5.01062 27.8547 4.72541C27.7268 4.47453 27.5229 4.27055 27.272 4.14272C26.9868 3.9974 26.6134 3.9974 25.8667 3.9974H23.4667C22.7199 3.9974 22.3466 3.9974 22.0613 4.14272C21.8105 4.27055 21.6065 4.47453 21.4787 4.72541C21.3333 5.01062 21.3333 5.38399 21.3333 6.13073V8.53073C21.3333 9.27747 21.3333 9.65083 21.4787 9.93605C21.6065 10.1869 21.8105 10.3909 22.0613 10.5187C22.3466 10.6641 22.7199 10.6641 23.4667 10.6641ZM6.13333 10.6641H8.53333C9.28007 10.6641 9.65344 10.6641 9.93865 10.5187C10.1895 10.3909 10.3935 10.1869 10.5213 9.93605C10.6667 9.65083 10.6667 9.27747 10.6667 8.53073V6.13073C10.6667 5.38399 10.6667 5.01062 10.5213 4.72541C10.3935 4.47453 10.1895 4.27055 9.93865 4.14272C9.65344 3.9974 9.28007 3.9974 8.53333 3.9974H6.13333C5.3866 3.9974 5.01323 3.9974 4.72801 4.14272C4.47713 4.27055 4.27316 4.47453 4.14532 4.72541C4 5.01062 4 5.38399 4 6.13073V8.53073C4 9.27747 4 9.65083 4.14532 9.93605C4.27316 10.1869 4.47713 10.3909 4.72801 10.5187C5.01323 10.6641 5.3866 10.6641 6.13333 10.6641Z" stroke="#001D3D" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
'''),
                  12.horizontalSpace,
                  Text(
                    AppLocalizations.of(context).inviteTenantAddViaQrCode,
                    style: AppTextStyleSU.regular16(AppColors.primaryColor),
                  ),
                ],
              ),
            ),
            16.verticalSpace,
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                AppLocalizations.of(context).inviteTenantSearchResult,
                style: AppTextStyleSU.regular16(AppColors.subTextColor),
              ),
            ),
            12.verticalSpace,
            Expanded(
              child: BlocBuilder<AddOccupantCubit, AddOccupantState>(
                builder: (context, state) {
                  if (state.isSearching) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (state.results.isEmpty) {
                    return Align(
                      alignment: Alignment.topLeft,
                      child: Text(
                        emailController.text.trim().length < 3
                            ? AppLocalizations.of(
                              context,
                            ).inviteTenantTypeAtLeast3Chars
                            : AppLocalizations.of(context).inviteTenantNoUsersFound,
                        style: AppTextStyleSU.regular14(AppColors.subTextColor),
                      ),
                    );
                  }

                  return ListView.separated(
                    itemCount: state.results.length,
                    separatorBuilder: (_, __) => 16.verticalSpace,
                    itemBuilder: (context, index) {
                      final user = state.results[index];
                      return _UserResultRow(user: user, onAdd: () => _addOccupant(user));
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _UserResultRow extends StatelessWidget {
  final TenantSearchItem user;
  final VoidCallback onAdd;

  const _UserResultRow({required this.user, required this.onAdd});

  @override
  Widget build(BuildContext context) {
    final hasPhoto = user.profilePhoto != null && user.profilePhoto!.isNotEmpty;
    return Row(
      children: [
        CircleAvatar(
          radius: 28,
          backgroundColor: AppColors.fieldBorderColor,
          backgroundImage: hasPhoto
              ? NetworkImage(user.profilePhoto!)
              : AssetImage(ImagePath.ownerTempImage3) as ImageProvider,
        ),
        12.horizontalSpace,
        Expanded(
          child: Text(
            user.displayName,
            style: AppTextStyleSU.semiBold16(AppColors.primaryColor),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        8.horizontalSpace,
        GestureDetector(
          onTap: onAdd,
          child: Text(
            AppLocalizations.of(context).inviteTenantInviteToLease,
            style: AppTextStyleSU.semiBold16(AppColors.blueSegment),
          ),
        ),
      ],
    );
  }
}
