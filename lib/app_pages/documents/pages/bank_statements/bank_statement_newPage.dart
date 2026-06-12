import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:revun/app_pages/documents/cubit/documents_cubit.dart';
import 'package:revun/app_pages/documents/cubit/documents_state.dart';
import 'package:revun/app_pages/documents/pages/bank_statements/bank_statements_dialog.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';

import '../../../../common_widget/app_loader.dart';
import '../../documents_view.dart';

class BankStatementsNewPageView extends StatefulWidget {
  const BankStatementsNewPageView({super.key});

  @override
  State<BankStatementsNewPageView> createState() =>
      _BankStatementsNewPageViewState();
}

class _BankStatementsNewPageViewState extends State<BankStatementsNewPageView> {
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

  void _openBankStatementDialog(int index) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.5),
      builder: (context) {
        return BankStatementSingleDialog(bankStatementIndex: index);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: CommonAppbar(title: AppLocalizations.of(context).bankStatementsTitle),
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
              AppLocalizations.of(context).bankStatementsTitle,
              style: AppTextStyleSU.semiBold16(AppColors.primaryText),
            ),
            SizedBox(width: 8),
            InkWell(
              onTap: () {
                context.read<DocumentsCubit>().openBankinfoDialog(context);
              },
              child: SvgIcon(
                assetPath: ImagePath.infoIcon,
                height: 16.h,
                width: 16.w,
              ),
            ),
          ],
        ),
      ),
      body: BlocBuilder<DocumentsCubit, DocumentsState>(
        builder: (context, state) {
          final bankStatementsList = state.bankStatementsList ?? [];

          if (bankStatementsList.isEmpty) {
            return Center(
              child: Text(
                AppLocalizations.of(context).bankStatementsEmpty,
                style: AppTextStyleSU.regular16(AppColors.primaryText),
              ),
            );
          }

          return ListView.separated(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
            itemCount: bankStatementsList.length,
            separatorBuilder: (context, index) => 16.verticalSpace,
            itemBuilder: (context, index) {
              final bankStatement = bankStatementsList[index];
              bool hasDocument =
                  bankStatement.bankStatementDoc != null &&
                  bankStatement.bankStatementDoc!.isNotEmpty;

              return DocRow2(
                totalSteps: 1,
                currentStep: hasDocument ? 1 : 0,
                status:
                    hasDocument
                        ? DocumentStatus.verified
                        : DocumentStatus.required,
                title: bankStatement.title ?? AppLocalizations.of(context).bankStatementSingleTitle,
                onTileTap: () {
                  _openBankStatementDialog(index);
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
