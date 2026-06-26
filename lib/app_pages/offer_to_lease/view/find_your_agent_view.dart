import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/app_pages/offer_to_lease/cubit/find_agent_cubit.dart';
import 'package:revun/app_pages/offer_to_lease/cubit/find_agent_state.dart';
import 'package:revun/app_pages/offer_to_lease/cubit/reserve_cubit.dart';
import 'package:revun/common_widget/app_bar_common.dart';
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/common_widget/keyboard_toolbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/models/agent_search/agent_search_response.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/stack_dialog_loader.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/navigation.dart';

class FindYourAgentView extends StatelessWidget {
  final String userRole;

  const FindYourAgentView({super.key, required this.userRole});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => FindAgentCubit()..loadInitial(),
      child: _FindYourAgentBody(userRole: userRole),
    );
  }
}

class _FindYourAgentBody extends StatefulWidget {
  final String userRole;

  const _FindYourAgentBody({required this.userRole});

  @override
  State<_FindYourAgentBody> createState() => _FindYourAgentBodyState();
}

class _FindYourAgentBodyState extends State<_FindYourAgentBody> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _searchFocusNode = FocusNode();
  Timer? _debounce;

  /// Selected agent id (survives list growth from pagination).
  String? _selectedId;

  bool _isKeyboardVisible = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _searchFocusNode.addListener(_onFocusChanged);
  }

  void _onFocusChanged() {
    final visible = _searchFocusNode.hasFocus;
    if (visible != _isKeyboardVisible) {
      setState(() => _isKeyboardVisible = visible);
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchFocusNode.removeListener(_onFocusChanged);
    _searchFocusNode.dispose();
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 300) {
      context.read<FindAgentCubit>().loadMore();
    }
  }

  void _onSearchChanged(String value) {
    setState(() => _selectedId = null);
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      context.read<FindAgentCubit>().search(value);
    });
  }

  String _formatCount(int n) {
    final s = n.toString();
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write(',');
      buf.write(s[i]);
    }
    return buf.toString();
  }

  Future<void> _continue(AgentItem agent) async {
    final reserveCubit = context.read<ReserveCubit>();
    reserveCubit.setAgentId(agent.id);

    // Persist the selected agent right away via PUT /my-stays/reserves.
    // Navigation continues regardless — the full offer is submitted again at
    // the end of the flow, so an early failure here isn't blocking.
    StackDialogLoader.show();
    await reserveCubit.submit();
    StackDialogLoader.hide();

    if (agent.isRevunBrokerage) {
      NavigationService.navigateTo(
        AppRoutes.offerMoveInSelectionView,
        arguments: {'userRole': widget.userRole},
      );
    } else {
      NavigationService.navigateTo(
        AppRoutes.representationStatusView,
        arguments: {
          'userRole': widget.userRole,
          'agentName': agent.displayName,
          'agentCompany': agent.brokerageName ?? '',
          'agentPhone': agent.phoneNumber.isEmpty ? null : agent.phoneNumber,
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBarCommon(
        assetPath: ImagePath.backThemeIcon,
        titleText: AppLocalizations.of(context).offerToLeaseFindYourAgent,
        iconHeight: 40,
      ),
      bottomNavigationBar: _isKeyboardVisible
          ? KeyboardToolbar(
              focusNodes: [_searchFocusNode],
              inBottomNavigationBar: true,
            )
          : null,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(20.w, 24.h, 20.w, 6.h),
            child: Text(
              AppLocalizations.of(context).offerToLeaseSearchForYourAgent,
              style: AppTextStyleSU.regular16(AppColors.textSecondary),
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: SizedBox(
              height: 50.h,
              child: TextField(
                controller: _searchController,
                focusNode: _searchFocusNode,
                onChanged: _onSearchChanged,
                style: AppTextStyleSU.regular18(AppColors.primaryText),
                decoration: InputDecoration(
                  hintText:
                      AppLocalizations.of(
                        context,
                      ).offerToLeaseSearchNameNumberBrokerage,
                  hintStyle: AppTextStyleSU.regular18(
                    AppColors.disableButtonTextColor,
                  ),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 14.h,
                  ),
                  prefixIcon:
                      _searchController.text.isEmpty
                          ? Padding(
                            padding: const EdgeInsets.fromLTRB(16, 17, 8, 17),
                            child: SvgPicture.string(
                              '''<svg width="18" height="18" viewBox="0 0 18 18" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M17 17L11.6667 11.6667M1 7.22222C1 8.03934 1.16094 8.84845 1.47364 9.60336C1.78633 10.3583 2.24466 11.0442 2.82245 11.622C3.40023 12.1998 4.08617 12.6581 4.84108 12.9708C5.596 13.2835 6.40511 13.4444 7.22222 13.4444C8.03934 13.4444 8.84845 13.2835 9.60336 12.9708C10.3583 12.6581 11.0442 12.1998 11.622 11.622C12.1998 11.0442 12.6581 10.3583 12.9708 9.60336C13.2835 8.84845 13.4444 8.03934 13.4444 7.22222C13.4444 6.40511 13.2835 5.596 12.9708 4.84108C12.6581 4.08617 12.1998 3.40023 11.622 2.82245C11.0442 2.24466 10.3583 1.78633 9.60336 1.47364C8.84845 1.16094 8.03934 1 7.22222 1C6.40511 1 5.596 1.16094 4.84108 1.47364C4.08617 1.78633 3.40023 2.24466 2.82245 2.82245C2.24466 3.40023 1.78633 4.08617 1.47364 4.84108C1.16094 5.596 1 6.40511 1 7.22222Z" stroke="#9AA2B0" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                            ),
                          )
                          : null,
                  suffixIcon:
                      _searchController.text.isNotEmpty
                          ? IconButton(
                            icon: Icon(
                              Icons.close,
                              size: 20.w,
                              color: AppColors.buttonDisabledColor,
                            ),
                            onPressed: () {
                              _searchController.clear();
                              _onSearchChanged('');
                            },
                          )
                          : null,
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.r),
                    borderSide: BorderSide(
                      color: AppColors.fieldBorderColor,
                      width: 1.5,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.r),
                    borderSide: BorderSide(
                      color: AppColors.buttonDisabledColor,
                      width: 1.5,
                    ),
                  ),
                ),
              ),
            ),
          ),
          BlocBuilder<FindAgentCubit, FindAgentState>(
            builder: (context, state) {
              return Padding(
                padding: EdgeInsets.fromLTRB(16.w, 24.h, 16.w, 12.h),
                child: Text(
                  "${_formatCount(state.totalCount)} agents found",
                  style: AppTextStyleSU.regular16(AppColors.subTextColor),
                ),
              );
            },
          ),
          Expanded(
            child: BlocBuilder<FindAgentCubit, FindAgentState>(
              builder: (context, state) {
                if (state.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (state.agents.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 32.w),
                      child: Text(
                        state.status == FindAgentStatus.failure
                            ? AppLocalizations.of(
                              context,
                            ).offerToLeaseCouldntLoadAgentsRetry
                            : AppLocalizations.of(
                              context,
                            ).offerToLeaseNoAgentsFound,
                        textAlign: TextAlign.center,
                        style: AppTextStyleSU.regular14(AppColors.subTextColor),
                      ),
                    ),
                  );
                }

                return ListView.separated(
                  controller: _scrollController,
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  itemCount: state.agents.length + (state.hasMore ? 1 : 0),
                  separatorBuilder: (_, __) => 12.verticalSpace,
                  itemBuilder: (context, index) {
                    if (index >= state.agents.length) {
                      return Padding(
                        padding: EdgeInsets.symmetric(vertical: 16.h),
                        child: const Center(
                          child: CircularProgressIndicator(),
                        ),
                      );
                    }
                    final agent = state.agents[index];
                    return _AgentCard(
                      agent: agent,
                      isSelected: _selectedId == agent.id,
                      onTap: () => setState(() => _selectedId = agent.id),
                    );
                  },
                );
              },
            ),
          ),
          BlocBuilder<FindAgentCubit, FindAgentState>(
            builder: (context, state) {
              if (_selectedId == null) return const SizedBox.shrink();
              final agent = state.agents.cast<AgentItem?>().firstWhere(
                    (a) => a?.id == _selectedId,
                    orElse: () => null,
                  );
              if (agent == null) return const SizedBox.shrink();
              return Padding(
                padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 42.h),
                child: AppCommonButtonContainer(
                  onPressed: () => _continue(agent),
                  text: AppLocalizations.of(context).offerToLeaseContinue,
                  borderRadius: BorderRadius.circular(16.r),
                  height: 50.h,
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _AgentCard extends StatelessWidget {
  final AgentItem agent;
  final bool isSelected;
  final VoidCallback onTap;

  const _AgentCard({
    required this.agent,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final hasBrokerage =
        agent.brokerageName != null && agent.brokerageName!.isNotEmpty;
    final hasPhone = agent.phoneNumber.isNotEmpty;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.fromLTRB(12.w, 16.h, 20.w, 16.h),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color:
                isSelected
                    ? AppColors.newPrimaryColor
                    : AppColors.fieldBorderColor,
            width: isSelected ? 2 : 1.5,
          ),
        ),
        child: Row(
          children: [
            _AgentAvatar(agent: agent),
            12.horizontalSpace,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    agent.displayName,
                    style: AppTextStyleSU.regular18(AppColors.primaryText),
                  ),
                  if (hasBrokerage) ...[
                    12.verticalSpace,
                    Text(
                      agent.brokerageName!,
                      style: AppTextStyleSU.regular14(AppColors.subTextColor),
                    ),
                  ],
                  if (hasPhone) ...[
                    4.verticalSpace,
                    Text(
                      agent.phoneNumber,
                      style: AppTextStyleSU.regular14(AppColors.subTextColor),
                    ),
                  ],
                  if (agent.rating != null) ...[
                    4.verticalSpace,
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.star_border,
                          size: 12.w,
                          color: AppColors.activeBorderColor,
                        ),
                        4.horizontalSpace,
                        Padding(
                          padding: const EdgeInsets.only(top: 2.0),
                          child: Text(
                            "${agent.rating} Rating",
                            style: AppTextStyleSU.regular12(
                              AppColors.activeBorderColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            _RadioIndicator(isSelected: isSelected),
          ],
        ),
      ),
    );
  }
}

class _AgentAvatar extends StatelessWidget {
  final AgentItem agent;

  const _AgentAvatar({required this.agent});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 64.w,
      height: 64.h,
      child: Stack(
        children: [
          Container(
            width: 64.w,
            height: 64.h,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.fieldBorderColor,
            ),
            child:
                agent.hasPhoto
                    ? Image.network(
                      agent.avatar!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _placeholderAvatar(),
                    )
                    : _placeholderAvatar(),
          ),
          if (agent.isVerified)
            Positioned(
              bottom: 0,
              right: 0,
              child: SvgPicture.string(
                '''<svg width="16" height="16" viewBox="0 0 16 16" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M7.31221 0.614571C7.70394 0.264545 8.29606 0.264545 8.68779 0.614571L10.1493 1.92046C10.3236 2.07625 10.5457 2.16823 10.7791 2.18135L12.7359 2.29137C13.2604 2.32086 13.6791 2.73956 13.7086 3.26406L13.8186 5.22088C13.8318 5.45432 13.9238 5.67638 14.0795 5.85073L15.3854 7.31221C15.7355 7.70394 15.7355 8.29606 15.3854 8.68779L14.0795 10.1493C13.9238 10.3236 13.8318 10.5457 13.8186 10.7791L13.7086 12.7359C13.6791 13.2604 13.2604 13.6791 12.7359 13.7086L10.7791 13.8186C10.5457 13.8318 10.3236 13.9238 10.1493 14.0795L8.68779 15.3854C8.29606 15.7355 7.70394 15.7355 7.31221 15.3854L5.85073 14.0795C5.67638 13.9238 5.45432 13.8318 5.22088 13.8186L3.26406 13.7086C2.73956 13.6791 2.32086 13.2604 2.29137 12.7359L2.18135 10.7791C2.16823 10.5457 2.07625 10.3236 1.92046 10.1493L0.614571 8.68779C0.264545 8.29606 0.264545 7.70394 0.614571 7.31221L1.92046 5.85073C2.07625 5.67638 2.16823 5.45432 2.18135 5.22088L2.29137 3.26406C2.32086 2.73956 2.73956 2.32086 3.26406 2.29137L5.22088 2.18135C5.45432 2.16823 5.67638 2.07625 5.85073 1.92046L7.31221 0.614571Z" fill="#0086FF"/>
<path d="M11.5104 5.40364C11.3687 5.24962 11.1817 5.16406 10.9833 5.16406C10.7849 5.16406 10.5979 5.24962 10.4563 5.40364L6.98225 9.21401L5.91115 8.03896C5.76947 7.88495 5.58245 7.79938 5.3841 7.79938C5.18575 7.79938 4.99873 7.88495 4.85705 8.03896C4.57369 8.34698 4.57369 8.84895 4.85705 9.15697L6.4552 10.9139C6.59688 11.0679 6.7839 11.1534 6.98225 11.1534C7.18061 11.1534 7.36762 11.0679 7.5093 10.9139L11.5104 6.52736C11.7937 6.21933 11.7937 5.71737 11.5104 5.40364Z" fill="white"/>
</svg>
''',
              ),
            ),
        ],
      ),
    );
  }

  Widget _placeholderAvatar() {
    return SvgPicture.string(
      '''<svg width="64" height="64" viewBox="0 0 64 64" fill="none" xmlns="http://www.w3.org/2000/svg">
<circle cx="32" cy="32" r="31.2" fill="#F6F7F8" stroke="#F3F4F6" stroke-width="1.6"/>
<path d="M41.3327 27.9974C41.3327 26.7717 41.0913 25.5581 40.6222 24.4257C40.1532 23.2933 39.4657 22.2644 38.599 21.3977C37.7323 20.5311 36.7034 19.8436 35.5711 19.3745C34.4387 18.9055 33.225 18.6641 31.9993 18.6641C30.7737 18.6641 29.56 18.9055 28.4276 19.3745C27.2953 19.8436 26.2664 20.5311 25.3997 21.3977C24.533 22.2644 23.8455 23.2933 23.3765 24.4257C22.9074 25.5581 22.666 26.7717 22.666 27.9974C22.666 30.4727 23.6493 32.8467 25.3997 34.5971C27.15 36.3474 29.524 37.3307 31.9993 37.3307C34.4747 37.3307 36.8487 36.3474 38.599 34.5971C40.3494 32.8467 41.3327 30.4727 41.3327 27.9974Z" stroke="#99A1AF" stroke-width="1.77778" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M58.6654 32.0026C58.6654 17.2746 46.7267 5.33594 31.9987 5.33594C17.2707 5.33594 5.33203 17.2746 5.33203 32.0026C5.33203 46.7306 17.2707 58.6693 31.9987 58.6693C46.7267 58.6693 58.6654 46.7306 58.6654 32.0026Z" stroke="#99A1AF" stroke-width="1.77778" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M48 53.3359C48 49.0925 46.3143 45.0228 43.3137 42.0222C40.3131 39.0216 36.2435 37.3359 32 37.3359C27.7565 37.3359 23.6869 39.0216 20.6863 42.0222C17.6857 45.0228 16 49.0925 16 53.3359" stroke="#99A1AF" stroke-width="1.77778" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
    );
  }
}

class _RadioIndicator extends StatelessWidget {
  final bool isSelected;

  const _RadioIndicator({required this.isSelected});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 24.w,
      height: 24.h,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.newPrimaryColor, width: 2),
        color: Colors.white,
      ),
      child:
          isSelected
              ? Center(
                child: Container(
                  width: 12.w,
                  height: 12.h,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.newPrimaryColor,
                  ),
                ),
              )
              : null,
    );
  }
}
