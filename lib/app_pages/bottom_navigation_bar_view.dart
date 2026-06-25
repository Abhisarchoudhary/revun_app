import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/api/api_service/auth_services.dart';
import 'package:revun/app_pages/agreement_dialog/agreement_dialog.dart';
import 'package:revun/app_pages/auth/cubit/auth_cubit.dart';
import 'package:revun/app_pages/chat/chat_view.dart';
import 'package:revun/app_pages/chat/cubit/chat/chat_cubit.dart';
import 'package:revun/app_pages/my_investments/my_investments_view.dart';
import 'package:revun/app_pages/my_investments/services/services_view.dart';
import 'package:revun/app_pages/onboarding/choose_user_type.dart';
import 'package:revun/app_pages/profile/profile_view.dart';
import 'package:revun/app_pages/reels/reels_preload_service.dart';
import 'package:revun/app_pages/reels/reels_view.dart';
import 'package:revun/app_pages/properties/cubit/map_cubit.dart';
import 'package:revun/app_pages/properties/cubit/map_state.dart';
import 'package:revun/app_pages/properties/properties_view.dart';
import 'package:revun/app_pages/your_tour/cubit/your_tour_cubit.dart';
import 'package:revun/app_pages/your_tour/cubit/your_tour_state.dart';
import 'package:revun/common_widget/compare_bottom_selection.dart';
import 'package:revun/common_widget/custom_bottom_navbar_widget.dart';
import 'package:revun/common_widget/home_tutorial_coach.dart';
import 'package:revun/common_widget/tour_starting_soon_popup.dart';
import 'package:revun/config/preferences_manager.dart';
import 'package:revun/models/tour_and_task/tour_and_task.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/services/push_notification_service.dart';
import 'package:revun/utils/constants.dart';
import 'package:revun/utils/navigation.dart';

class BottomNavigationBarView extends StatefulWidget {
  final int? initialIndex;
  final List<Widget>? pages;
  final WidgetBuilder? onPageLoadDialog;

  const BottomNavigationBarView({
    super.key,
    this.initialIndex,
    this.pages,
    this.onPageLoadDialog,
  });

  @override
  State<BottomNavigationBarView> createState() =>
      _BottomNavigationBarViewState();
}

class _BottomNavigationBarViewState extends State<BottomNavigationBarView> {
  late int _currentPageIndex;

  final pagesList = [];
  final ValueNotifier<Tour?> _upcomingTour = ValueNotifier(null);
  final ValueNotifier<int> _minutesUntilStart = ValueNotifier(0);

  // Tutorial coach mark keys
  final GlobalKey _homesTabKey = GlobalKey();
  final GlobalKey _toursTabKey = GlobalKey();
  final GlobalKey _mapButtonKey = GlobalKey();
  final GlobalKey _filterButtonKey = GlobalKey();
  final GlobalKey _wishlistButtonKey = GlobalKey();
  final GlobalKey _calendarButtonKey = GlobalKey();
  late final HomeTutorialCoach _homeTutorialCoach;

  @override
  void initState() {
    _currentPageIndex = widget.initialIndex ?? 0;

    _homeTutorialCoach = HomeTutorialCoach(
      homesTabKey: _homesTabKey,
      toursTabKey: _toursTabKey,
      mapButtonKey: _mapButtonKey,
      filterButtonKey: _filterButtonKey,
      wishlistButtonKey: _wishlistButtonKey,
      calendarButtonKey: _calendarButtonKey,
    );

    pagesList.addAll(_getPages());
    // Warm the reels feed + first video so the Reels tab plays instantly.
    ReelsPreloadService.instance.warmUp();
    context.read<AuthCubit>().getMeData();
    context.read<ChatCubit>().initializeChat(context);
    _registerForPushNotifications();
    super.initState();

    if (widget.onPageLoadDialog != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        showDialog(context: context, builder: widget.onPageLoadDialog!);
      });
    }

    // Check for upcoming tours after first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkUpcomingTours();
      _showAgreementBanner();
    });
  }

  /// Ask for notification permission + FCM token once the user is logged in.
  /// The backend registration call is left as a TODO inside the service until
  /// the device-register API is available.
  void _registerForPushNotifications() {
    if (token == null) {
      return;
    }
    PushNotificationService.requestPermissionAndGetToken();
  }

  List<Widget> _getPages() {
    if (widget.pages != null && widget.pages!.isNotEmpty) return widget.pages!;

    UserRole userRole = UserRole.fromString(
      PreferencesManager.getString("userRole") ?? UserRole.tenant.name,
    );

    return [
      userRole == UserRole.owner
          ? MyInvestmentsView(fromHome: true)
          : PropertiesView(
            mapButtonKey: _mapButtonKey,
            filterButtonKey: _filterButtonKey,
            wishlistButtonKey: _wishlistButtonKey,
            calendarButtonKey: _calendarButtonKey,
          ),
      ServicesView(showAppBar: false),
      ReelsView(
        // Back on the Reels tab returns to Home rather than popping the nav.
        onBack: () {
          if (_currentPageIndex == 0) return;
          setState(() => _currentPageIndex = 0);
        },
      ),
      ChatView(),
      ProfileView(),
    ];
  }

  void _checkUpcomingTours() {
    final tourState = context.read<YourTourCubit>().state;
    final tours = tourState.tourAndTaskResponse?.data?.tours;
    if (tours == null || tours.isEmpty) return;

    final now = DateTime.now();
    for (final tour in tours) {
      if (tour.date == null) continue;
      if (tour.propertyScheduleStatus != PropertyScheduleStatus.completed &&
          tour.propertyScheduleStatus != PropertyScheduleStatus.pending)
        continue;

      final diff = tour.date!.difference(now);
      if (diff.inMinutes > 0 && diff.inMinutes <= 30) {
        _upcomingTour.value = tour;
        _minutesUntilStart.value = diff.inMinutes;
        break;
      }
    }
  }

  void _showAgreementBanner() async {
    void scheduleTutorial() {
      if (!mounted) return;
      Future.delayed(const Duration(milliseconds: 300), () {
        if (mounted) _homeTutorialCoach.show(context);
      });
    }

    // Agreement applies to logged-in users only; guests just get the tutorial.
    if (token == null) {
      scheduleTutorial();
      return;
    }

    // Only show AgreementDialog when server says trreb_agreement is not true.
    final me = await AuthServices.getMe();
    if (me?.data?.trrebAgreement == true) {
      await PreferencesManager.setBool("agreement_accepted", true);
      scheduleTutorial();
      return;
    }

    if (!mounted) return;
    final bool result = await AgreementDialog.show(context) ?? false;
    if (result) {
      await PreferencesManager.setBool("agreement_accepted", true);
    }

    scheduleTutorial();
  }

  @override
  void dispose() {
    _upcomingTour.dispose();
    _minutesUntilStart.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      bottom: false,
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        body: Stack(
          children: [
            pagesList[_currentPageIndex],

            BlocListener<YourTourCubit, YourTourState>(
              listenWhen:
                  (prev, curr) =>
                      prev.tourAndTaskResponse != curr.tourAndTaskResponse,
              listener: (_, __) => _checkUpcomingTours(),
              child: const SizedBox.shrink(),
            ),

            BlocBuilder<MapCubit, MapState>(
              builder: (context, state) {
                if (state.enableCompareSelection) {
                  return Positioned(
                    bottom: 0,
                    child: CompareBottomSelection(
                      propertiesList: state.selectedProperties,
                    ),
                  );
                } else {
                  return CustomBottomNavBar(
                    currentIndex: _currentPageIndex,
                    homesTabKey: _homesTabKey,
                    toursTabKey: _toursTabKey,
                    onTap: (index) {
                      FocusScope.of(context).unfocus();
                      setState(() {
                        _currentPageIndex = index;
                      });
                    },
                  );
                }
              },
            ),

            // Tour starting soon popup
            ValueListenableBuilder<Tour?>(
              valueListenable: _upcomingTour,
              builder: (_, tour, __) {
                if (tour == null) return const SizedBox.shrink();
                return Positioned(
                  left: 16.w,
                  right: 16.w,
                  bottom: 140.h,
                  child: TourStartingSoonPopup(
                    tour: tour,
                    minutesUntilStart: _minutesUntilStart.value,
                    onDismiss: () {
                      _upcomingTour.value = null;
                    },
                    onRunningLate: () {
                      _upcomingTour.value = null;
                      NavigationService.navigateTo(
                        AppRoutes.runningLateView,
                        arguments: tour,
                      );
                    },
                    onOnTheWay: () {
                      _upcomingTour.value = null;
                      // TODO: Handle on-the-way action
                    },
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
