import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/settings/common_privacy_selection_screen.dart';
import 'package:revun/app_pages/settings/media/cubit/media_settings_cubit.dart';
import 'package:revun/app_pages/settings/media/cubit/media_settings_state.dart';
import 'package:revun/app_pages/settings/media/media_auto_download_options_page.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/models/settings/media_settings.dart';
import 'package:revun/models/settings/notification.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class MediaSettingPage extends StatefulWidget {
  const MediaSettingPage({super.key});

  @override
  State<MediaSettingPage> createState() => _MediaSettingPageState();
}

class _MediaSettingPageState extends State<MediaSettingPage> {
  bool _hasInitialized = false;

  static final _qualityOptions = [
    SelectionOption(id: 'standard', title: 'Standard (default)', subtitle: ''),
    SelectionOption(
      id: 'hd',
      title: 'HD quality',
      subtitle: 'Size would be around 3x larger than the standard.',
    ),
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_hasInitialized) {
      _hasInitialized = true;
      context.read<MediaSettingsCubit>().fetchSettings();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: AppLocalizations.of(context).mediaSettingsTitle),
      body: BlocBuilder<MediaSettingsCubit, MediaSettingsState>(
        builder: (context, state) {
          if (state.isLoading && state.settings == null) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.errorMessage != null && state.settings == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    state.errorMessage ??
                        AppLocalizations.of(context).mediaErrorLoadingSettings,
                    style: const TextStyle(color: Colors.red),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      context.read<MediaSettingsCubit>().fetchSettings();
                    },
                    child: Text(AppLocalizations.of(context).retry),
                  ),
                ],
              ),
            );
          }

          final s = state.settings;
          final uploadQuality = s?.uploadQuality ?? 'standard';
          final downloadQuality = s?.downloadQuality ?? 'standard';
          final autoDownload = s?.autoDownload ?? false;

          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildNavItem(
                  context,
                  title: AppLocalizations.of(context).mediaUploadQuality,
                  currentValue:
                      uploadQuality == 'hd'
                          ? AppLocalizations.of(context).mediaHdQuality
                          : AppLocalizations.of(context).mediaStandard,
                  headingText:
                      AppLocalizations.of(context).mediaUploadQualityHeading,
                  options: _qualityOptions,
                  initialSelectionId: uploadQuality,
                  onSelectionChanged: (id) {
                    context.read<MediaSettingsCubit>().updateUploadQuality(id);
                  },
                ),
                _buildNavItem(
                  context,
                  title: AppLocalizations.of(context).mediaDownloadQuality,
                  currentValue:
                      downloadQuality == 'hd'
                          ? AppLocalizations.of(context).mediaHdQuality
                          : AppLocalizations.of(context).mediaStandard,
                  headingText:
                      AppLocalizations.of(context).mediaDownloadQualityHeading,
                  options: _qualityOptions,
                  initialSelectionId: downloadQuality,
                  onSelectionChanged: (id) {
                    context.read<MediaSettingsCubit>().updateDownloadQuality(
                      id,
                    );
                  },
                ),
                10.verticalSpace,
                _buildToggleItem(
                  title: AppLocalizations.of(context).mediaAutoDownload,
                  subtitle:
                      AppLocalizations.of(context).mediaAutoDownloadSubtitle,
                  value: autoDownload,
                  onChanged: (val) {
                    context.read<MediaSettingsCubit>().toggleAutoDownload(val);
                  },
                ),
                10.verticalSpace,
                _buildSectionHeader(
                  AppLocalizations.of(context).mediaAutoDownloadsHeader,
                ),
                10.verticalSpace,
                _buildAutoDownloadNavItem(
                  context,
                  title: AppLocalizations.of(context).mediaOverMobileData,
                  currentValue: _formatAutoDownloadSummary(
                    s?.autoDownloadMobileData,
                  ),
                  isWifi: false,
                ),
                _buildAutoDownloadNavItem(
                  context,
                  title: AppLocalizations.of(context).mediaOverWifi,
                  currentValue: _formatAutoDownloadSummary(s?.autoDownloadWifi),
                  isWifi: true,
                ),
                const SizedBox(height: 40),
              ],
            ),
          );
        },
      ),
    );
  }

  String _formatAutoDownloadSummary(AutoDownloadOptions? opts) {
    if (opts == null) return 'None';
    final parts = <String>[];
    if (opts.photos == true) parts.add('Photos');
    if (opts.audio == true) parts.add('Audio');
    if (opts.videos == true) parts.add('Videos');
    if (opts.documents == true) parts.add('Documents');
    return parts.isEmpty ? 'None' : parts.join(', ');
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 10),
      child: Text(
        title,
        style: AppTextStyleSU.semiBold14(AppColors.subTextColor2),
      ),
    );
  }

  Widget _buildNavItem(
    BuildContext context, {
    required String title,
    required String currentValue,
    String? headingText,
    required List<SelectionOption> options,
    required String initialSelectionId,
    required ValueChanged<String> onSelectionChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14.0),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder:
                  (context) => GenericSelectionScreen(
                    headingText: headingText,
                    pageTitle: title,
                    options: options,
                    initialSelectionId: initialSelectionId,
                    onSelectionChanged: onSelectionChanged,
                  ),
            ),
          );
        },
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyleSU.regular18(AppColors.primaryColor),
                ),
                8.verticalSpace,
                Text(
                  currentValue,
                  style: AppTextStyleSU.regular14(AppColors.subTextColor2),
                ),
              ],
            ),
            const Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: AppColors.primaryColor,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAutoDownloadNavItem(
    BuildContext context, {
    required String title,
    required String currentValue,
    required bool isWifi,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14.0),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder:
                  (context) => MediaAutoDownloadOptionsPage(isWifi: isWifi),
            ),
          );
        },
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyleSU.regular18(AppColors.primaryColor),
                ),
                8.verticalSpace,
                Text(
                  currentValue,
                  style: AppTextStyleSU.regular14(AppColors.subTextColor2),
                ),
              ],
            ),
            const Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: AppColors.primaryColor,
            ),
          ],
        ),
      ),
    );
  }
}

Widget _buildToggleItem({
  required String title,
  required String subtitle,
  required bool value,
  required ValueChanged<bool> onChanged,
}) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 14.0),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTextStyleSU.regular18(AppColors.primaryColor),
              ),
              8.verticalSpace,
              Text(
                subtitle,
                style: AppTextStyleSU.regular14(
                  AppColors.subTextColor2,
                ).copyWith(height: 1.4),
              ),
            ],
          ),
        ),
        const SizedBox(width: 16),
        SizedBox(
          width: 50,
          child: Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: AppColors.newPrimaryColor,
            activeTrackColor: AppColors.primaryBlurColor,
            inactiveThumbColor: Colors.white,
            inactiveTrackColor: Colors.grey.shade300,
            trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
            thumbIcon: WidgetStateProperty.resolveWith<Icon?>((states) {
              if (states.contains(WidgetState.selected)) {
                return const Icon(
                  Icons.check,
                  color: AppColors.textWhiteColor,
                  size: 16,
                );
              }
              return const Icon(
                Icons.circle,
                color: Colors.transparent,
                size: 16,
              );
            }),
          ),
        ),
      ],
    ),
  );
}
