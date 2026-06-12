import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/settings/media/cubit/media_settings_cubit.dart';
import 'package:revun/app_pages/settings/media/cubit/media_settings_state.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/models/settings/media_settings.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

/// Screen for auto-download options (Photos, Audio, Videos, Documents)
/// over mobile data or Wi-Fi. [isWifi] true = Wi-Fi, false = mobile data.
class MediaAutoDownloadOptionsPage extends StatelessWidget {
  final bool isWifi;

  const MediaAutoDownloadOptionsPage({super.key, required this.isWifi});

  static const _keys = ['photos', 'audio', 'videos', 'documents'];

  String _labelForKey(BuildContext context, String key) {
    final l10n = AppLocalizations.of(context);
    switch (key) {
      case 'photos':
        return l10n.mediaAutoDownloadPhotos;
      case 'audio':
        return l10n.mediaAutoDownloadAudio;
      case 'videos':
        return l10n.mediaAutoDownloadVideos;
      case 'documents':
        return l10n.mediaAutoDownloadDocuments;
      default:
        return key;
    }
  }

  AutoDownloadOptions? _optionsFromSettings(MediaSettingsData? s) {
    return isWifi ? s?.autoDownloadWifi : s?.autoDownloadMobileData;
  }

  Future<void> _onToggle(BuildContext context, String key, bool value) async {
    final map = <String, bool>{key: value};
    if (isWifi) {
      await context.read<MediaSettingsCubit>().updateAutoDownloadWifi(map);
    } else {
      await context.read<MediaSettingsCubit>().updateAutoDownloadMobileData(
        map,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final title =
        isWifi
            ? AppLocalizations.of(context).mediaAutoDownloadOverWifi
            : AppLocalizations.of(context).mediaAutoDownloadOverMobileData;

    return Scaffold(
      appBar: CommonAppbar(title: title),
      body: BlocBuilder<MediaSettingsCubit, MediaSettingsState>(
        builder: (context, state) {
          final opts = _optionsFromSettings(state.settings);

          return ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            itemCount: _keys.length,
            separatorBuilder: (_, __) => const SizedBox(height: 30),
            itemBuilder: (context, index) {
              final key = _keys[index];
              final label = _labelForKey(context, key);
              final value = _valueForKey(opts, key);

              return InkWell(
                onTap: () => _onToggle(context, key, !value),
                overlayColor: WidgetStateProperty.all(Colors.transparent),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      label,
                      style: AppTextStyleSU.regular16(
                        AppColors.primaryColor,
                      ).copyWith(height: 1.4),
                    ),
                    SizedBox(
                      height: 24.h,
                      width: 24.w,
                      child: Checkbox(
                        value: value,
                        activeColor: AppColors.primaryColor,
                        checkColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(4),
                        ),
                        side: const BorderSide(
                          color: AppColors.primaryColor,
                          width: 1.5,
                        ),
                        onChanged: (v) => _onToggle(context, key, v ?? false),
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  bool _valueForKey(AutoDownloadOptions? opts, String key) {
    if (opts == null) return false;
    switch (key) {
      case 'photos':
        return opts.photos ?? false;
      case 'audio':
        return opts.audio ?? false;
      case 'videos':
        return opts.videos ?? false;
      case 'documents':
        return opts.documents ?? false;
      default:
        return false;
    }
  }
}
