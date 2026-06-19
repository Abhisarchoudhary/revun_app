import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/api/api_service/my_stays_service.dart';
import 'package:revun/app_pages/auth/cubit/auth_cubit.dart';
import 'package:revun/app_pages/my_stays/maintenance/maintenance_issue_details_screen.dart';
import 'package:revun/common_widget/app_cache_image.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/models/my_stays/reserve.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/constants.dart';

class SelectPropertyForWorkScreen extends StatefulWidget {
  const SelectPropertyForWorkScreen({super.key});

  static Route route() => MaterialPageRoute(
    builder: (_) => const SelectPropertyForWorkScreen(),
    settings: const RouteSettings(name: '/select_property_for_work'),
  );

  @override
  State<SelectPropertyForWorkScreen> createState() =>
      _SelectPropertyForWorkScreenState();
}

class _SelectPropertyForWorkScreenState
    extends State<SelectPropertyForWorkScreen> {
  final TextEditingController _searchController = TextEditingController();

  /// Accepted reserves the logged-in user can request work on, deduped by
  /// property. A shuffled fallback image is assigned per property up-front so
  /// cards keep a stable image across search/rebuilds.
  List<_PropertyData> _properties = [];
  ApiResponseState _state = ApiResponseState.loading;
  String _query = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _fetchProperties());
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchProperties() async {
    final tenantId = context.read<AuthCubit>().state.userData?.id;
    if (tenantId == null || tenantId.isEmpty) {
      if (mounted) setState(() => _state = ApiResponseState.error);
      return;
    }

    if (mounted) setState(() => _state = ApiResponseState.loading);

    // Reserves the user owns plus the ones they only occupy — mirrors My Stays.
    final results = await Future.wait([
      MyStaysService.getReserves(tenantId: tenantId),
      MyStaysService.getOccupantReserves(tenantId: tenantId),
    ]);
    if (!mounted) return;

    // Keep only accepted stays, deduped by property id.
    final byProperty = <String, Reserve>{};
    for (final reserve in results.expand((r) => r)) {
      if (reserve.status?.toUpperCase() != 'ACCEPTED') continue;
      final key = reserve.propertyId ?? reserve.property?.id ?? reserve.id;
      if (key == null) continue;
      byProperty.putIfAbsent(key, () => reserve);
    }

    final fallbackImages = getShuffledImages();
    final properties = <_PropertyData>[];
    var i = 0;
    for (final reserve in byProperty.values) {
      properties.add(
        _PropertyData(
          reserve: reserve,
          address: _addressOf(reserve),
          thumbnailUrl: reserve.property?.thumbnailUrl,
          fallbackImage: fallbackImages[i % fallbackImages.length],
        ),
      );
      i++;
    }

    setState(() {
      _properties = properties;
      _state = properties.isEmpty
          ? ApiResponseState.noData
          : ApiResponseState.success;
    });
  }

  String _addressOf(Reserve reserve) {
    final p = reserve.property;
    final parts = <String>[
      if (p?.address != null && p!.address!.isNotEmpty) p.address!,
      if (p?.city != null && p!.city!.isNotEmpty) p.city!,
    ];
    return parts.isEmpty ? '--' : parts.join(', ');
  }

  List<_PropertyData> get _filteredProperties {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return _properties;
    return _properties
        .where((p) => p.address.toLowerCase().contains(q))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            _buildSearchHeader(context),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 0, vertical: 12.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      child: Padding(
                        padding: EdgeInsets.only(bottom: 16.h),
                        child: Text.rich(
                          TextSpan(
                            text: AppLocalizations.of(
                              context,
                            ).selectPropertyForWorkPrefix,
                            style: AppTextStyleSU.semiBold24(
                              AppColors.primaryText,
                            ),
                            children: [
                              TextSpan(
                                text: AppLocalizations.of(
                                  context,
                                ).selectPropertyForWorkHighlight,
                                style: AppTextStyleSU.semiBold24(
                                  const Color(0xFF176FEB),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    _buildBody(context),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    if (_state == ApiResponseState.loading) {
      return Padding(
        padding: EdgeInsets.only(top: 80.h),
        child: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_state == ApiResponseState.error) {
      return _buildMessage("Couldn't load your properties.");
    }

    final properties = _filteredProperties;
    if (properties.isEmpty) {
      return _buildMessage(
        _query.trim().isNotEmpty
            ? 'No properties match your search.'
            : 'No accepted properties yet.',
      );
    }

    return Wrap(
      spacing: 5.w,
      runSpacing: 5.h,
      children: properties.map((p) => _PropertyCard(property: p)).toList(),
    );
  }

  Widget _buildMessage(String message) => Padding(
    padding: EdgeInsets.only(top: 80.h),
    child: Center(
      child: Text(
        message,
        style: AppTextStyleSU.regular16(AppColors.secondaryText),
      ),
    ),
  );

  Widget _buildSearchHeader(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Padding(
              padding: EdgeInsets.only(right: 8.w),
              child: SizedBox(
                width: 48.w,
                height: 48.w,
                child: const Center(
                  child: Icon(Icons.arrow_back_ios_new, size: 20),
                ),
              ),
            ),
          ),
          Expanded(
            child: Container(
              height: 48.h,
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              decoration: BoxDecoration(
                color: AppColors.dividerColor,
                borderRadius: BorderRadius.circular(100.r),
              ),
              child: Row(
                children: [
                  SvgPicture.string(
                    '''<svg width="18" height="18" viewBox="0 0 18 18" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M17 17L11.6667 11.6667M1 7.22222C1 8.03934 1.16094 8.84845 1.47364 9.60336C1.78633 10.3583 2.24466 11.0442 2.82245 11.622C3.40023 12.1998 4.08617 12.6581 4.84108 12.9708C5.596 13.2835 6.40511 13.4444 7.22222 13.4444C8.03934 13.4444 8.84845 13.2835 9.60336 12.9708C10.3583 12.6581 11.0442 12.1998 11.622 11.622C12.1998 11.0442 12.6581 10.3583 12.9708 9.60336C13.2835 8.84845 13.4444 8.03934 13.4444 7.22222C13.4444 6.40511 13.2835 5.596 12.9708 4.84108C12.6581 4.08617 12.1998 3.40023 11.622 2.82245C11.0442 2.24466 10.3583 1.78633 9.60336 1.47364C8.84845 1.16094 8.03934 1 7.22222 1C6.40511 1 5.596 1.16094 4.84108 1.47364C4.08617 1.78633 3.40023 2.24466 2.82245 2.82245C2.24466 3.40023 1.78633 4.08617 1.47364 4.84108C1.16094 5.596 1 6.40511 1 7.22222Z" stroke="#6E7787" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                  ),
                  8.horizontalSpace,
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      onChanged: (value) => setState(() => _query = value),
                      style: AppTextStyleSU.regular16(AppColors.primaryText),
                      cursorColor: AppColors.primaryText,
                      textInputAction: TextInputAction.search,
                      decoration: InputDecoration(
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                        border: InputBorder.none,
                        hintText: AppLocalizations.of(
                          context,
                        ).selectPropertySearchHint,
                        hintStyle: AppTextStyleSU.regular16(
                          AppColors.activeBorderColor,
                        ),
                      ),
                    ),
                  ),
                  if (_query.isNotEmpty)
                    GestureDetector(
                      onTap: () {
                        _searchController.clear();
                        setState(() => _query = '');
                      },
                      child: Icon(
                        Icons.close,
                        size: 18.w,
                        color: AppColors.activeBorderColor,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PropertyData {
  final Reserve reserve;
  final String address;
  final String? thumbnailUrl;
  final String fallbackImage;

  const _PropertyData({
    required this.reserve,
    required this.address,
    required this.thumbnailUrl,
    required this.fallbackImage,
  });

  String get tag => 'My stays';
}

class _PropertyCard extends StatelessWidget {
  final _PropertyData property;

  const _PropertyCard({required this.property});

  @override
  Widget build(BuildContext context) {
    final cardSize = (MediaQuery.of(context).size.width - 5) / 2;
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const MaintenanceIssueDetailsScreen(),
          ),
        );
      },
      child: SizedBox(
        width: cardSize,
        height: cardSize,
        child: Stack(
          fit: StackFit.expand,
          children: [
            property.thumbnailUrl != null && property.thumbnailUrl!.isNotEmpty
                ? AppCacheImage(
                    url: property.thumbnailUrl!,
                    fit: BoxFit.cover,
                  )
                : Image.asset(property.fallbackImage, fit: BoxFit.cover),
            // Tag at top-left
            Positioned(
              top: 8.h,
              left: 8.w,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24.r),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 8.w,
                      vertical: 4.h,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primaryText.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(24.r),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.location_on_outlined,
                          size: 16.w,
                          color: Colors.white,
                        ),
                        2.horizontalSpace,
                        Text(
                          property.tag,
                          style: AppTextStyleSU.regular12(Colors.white),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            // Address bar at bottom
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: ClipRect(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 3.55, sigmaY: 3.55),
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 8.w,
                      vertical: 4.h,
                    ),
                    color: AppColors.primaryText.withValues(alpha: 0.3),
                    child: Text(
                      property.address,
                      style: AppTextStyleSU.regular12(Colors.white),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
