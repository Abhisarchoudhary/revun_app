import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/l10n/app_locales.dart';
import 'package:revun/l10n/cubit/locale_cubit.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/api/api_service/account_details.dart';
import 'package:revun/app_pages/account_details/cubit/account_details_cubit.dart';
import 'package:revun/app_pages/add_event/cubit/add_event_cubit.dart';
import 'package:revun/app_pages/add_property/add_property_cubit.dart';
import 'package:revun/app_pages/auth/cubit/auth_cubit.dart';
import 'package:revun/app_pages/chat/cubit/chat/chat_cubit.dart';
import 'package:revun/app_pages/common_pages/error_page_view.dart';
import 'package:revun/app_pages/current_residence/cubit/current_residence_cubit.dart';
import 'package:revun/app_pages/documents/cubit/documents_cubit.dart';
import 'package:revun/app_pages/event_scheduling/cubit/event_scheduling_cubit.dart';
import 'package:revun/app_pages/identity_verification/cubit/identity_cubit.dart';
import 'package:revun/app_pages/invite_tenant/cubit/addtetant_sourceIcome_cubit.dart';
import 'package:revun/app_pages/offer_to_lease/cubit/reserve_cubit.dart';
import 'package:revun/app_pages/personal_information/cubit/personal_information_cubit.dart';
import 'package:revun/app_pages/pets/cubit/pets_cubit.dart';
import 'package:revun/app_pages/profile/cubit/profile_cubit.dart';
import 'package:revun/app_pages/properties/cubit/map_cubit.dart';
import 'package:revun/app_pages/property_details/cubit/property_detail_cubit.dart';
import 'package:revun/app_pages/properties/cubit/rental_preferences_cubit.dart';
import 'package:revun/app_pages/references/cubit/references_cubit.dart';
import 'package:revun/app_pages/roomates/cubit/roommate_profile_cubit.dart';
import 'package:revun/app_pages/schedule_tour/cubit/schedule_tour_cubit.dart';
import 'package:revun/app_pages/settings/accounts_detail/cubit/account_detail_cubit.dart';
import 'package:revun/app_pages/settings/cubit/validate_password_cubit.dart';
import 'package:revun/app_pages/source_of_income/cubit/source_of_icome_cubit.dart';
import 'package:revun/app_pages/vehicles/cubit/vehicles_cubit.dart';
import 'package:revun/app_pages/wishlist/cubit/wishlist_cubit.dart';
import 'package:revun/app_pages/your_tour/cubit/your_tour_cubit.dart';
import 'package:revun/common_widget/voice_search_button.dart';
import 'package:revun/config/preferences_manager.dart';
import 'package:revun/firebase_options.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/services/chottu_link_service.dart';
import 'package:revun/services/push_notification_service.dart';
import 'package:revun/services/secure_storage_service.dart';
import 'package:revun/theme/app_theme.dart';
import 'package:revun/utils/constants.dart';
import 'package:revun/utils/navigation.dart';
import 'package:stream_chat_flutter/stream_chat_flutter.dart';

import 'app_pages/bank_details/cubit/bank_details_cubit.dart';
import 'app_pages/bank_details/cubit/introductory_video_cubit.dart';
import 'app_pages/chat/cubit/incoming_call/incoming_call_cubit.dart';
import 'app_pages/emergency_contact/cubit/emergency_contact_cubit.dart';
import 'app_pages/invite_tenant/cubit/add_tentants_cubit.dart';
import 'app_pages/invite_tenant/cubit/addtetant_information1_cubit.dart';
import 'app_pages/settings/help_and_feedback/lodge_dispute/create_dispute/cubit/create_dispute_cubit.dart';
import 'app_pages/settings/help_and_feedback/raise_ticket/cubit/support_ticket_cubit.dart';
import 'app_pages/settings/media/cubit/media_settings_cubit.dart';
import 'app_pages/settings/notification/cubit/notification_settings_cubit.dart';
import 'app_pages/settings/privacy_and_security/app_lock_verify_screen.dart';
import 'app_pages/settings/privacy_and_security/cubit/login_activity_cubit.dart';

late final FirebaseApp app;
late final FirebaseAuth auth;

// Future<void> main() async {
//   WidgetsFlutterBinding.ensureInitialized();
//   await ScreenUtil.ensureScreenSize();
//   SystemChrome.setSystemUIOverlayStyle(
//     const SystemUiOverlayStyle(
//       statusBarColor: Colors.transparent,
//       statusBarIconBrightness: Brightness.dark,
//       statusBarBrightness: Brightness.light,
//     ),
//   );
//   SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
//
//   app = await Firebase.initializeApp(
//     options: DefaultFirebaseOptions.currentPlatform,
//   );
//
//   auth = FirebaseAuth.instanceFor(app: app);
//
//   PreferencesManager.init().then((value) {
//     token = PreferencesManager.getAccessToken();
//     print('token: $token');
//     runApp(const MyApp());
//     // runApp(
//     //   DevicePreview(enabled: !kReleaseMode, builder: (context) => MyApp()),
//     // );
//   });
// }

Future<void> main() async {
  //🔐 Wrap everything in runZonedGuarded
  runZonedGuarded(
    () async {
      WidgetsFlutterBinding.ensureInitialized();
      await ScreenUtil.ensureScreenSize();
      SystemChrome.setSystemUIOverlayStyle(
        const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
          statusBarBrightness: Brightness.light,
        ),
      );
      SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
      // Flutter framework-level error handling (e.g. build method errors)
      FlutterError.onError = (FlutterErrorDetails details) {
        FlutterError.presentError(details);
        // You can log this to Crashlytics or any logging service
        // FirebaseCrashlytics.instance.recordFlutterFatalError(details);
      };

      // Custom error UI for Flutter widget tree errors
      ErrorWidget.builder = (FlutterErrorDetails details) {
        return ErrorPageView(errorDetails: details);
      };

      // 🔥 Initialize Firebase.
      // On Android the native FirebaseInitProvider auto-initializes the
      // [DEFAULT] app from google-services.json before Dart runs. When the
      // Dart firebase_options differ from that native config,
      // Firebase.initializeApp(options:) throws [core/duplicate-app]. Reuse the
      // already-initialized native app in that case.
      try {
        app = await Firebase.initializeApp(
          options: DefaultFirebaseOptions.currentPlatform,
        );
      } on FirebaseException catch (e) {
        if (e.code == 'duplicate-app') {
          app = Firebase.app();
        } else {
          rethrow;
        }
      }

      auth = FirebaseAuth.instanceFor(app: app);

      // 🔔 Register FCM channels + foreground/background/tap listeners.
      // Token + permission are requested on the home screen after login.
      await PushNotificationService.init();

      // 🔗 Chottu Link: init SDK + listen for property deep links.
      // Fire-and-forget — a hung or failed deep-link SDK init must NEVER block
      // app startup (a bare `await` here stranded the app on the native splash).
      // init() is self-guarded (timeout + catch); attach the listener only once
      // it settles so deep links work when the SDK is ready.
      unawaited(
        ChottuLinkService.init().then((_) => ChottuLinkService.listenDeepLinks()),
      );

      PreferencesManager.init().then((value) {
        // PreferencesManager.clear();
        token = PreferencesManager.getAccessToken();
        isUserFaceVerified = PreferencesManager.getBool(
          PreferencesKeys.isUserFaceVerified,
        );
        // isUserFaceVerified = true;
        print('token: $token');
        runApp(const MyApp());
        // Best-effort: refresh face-verification status from the API. Fired
        // after runApp and never awaited so a slow/failed call can't block
        // startup (the pref-loaded value above is the instant-boot fallback).
        AccountDetailsService.syncFaceVerificationStatus();
      });
    },
    (error, stackTrace) {
      /// 🌐 Global async error handling
      // Surface uncaught errors instead of silently swallowing them, otherwise
      // a failed init leaves the app stuck on the native splash with no clue.
      debugPrint('Uncaught zone error: $error\n$stackTrace');
      // if(kReleaseMode) {
      //   NavigationService.navigateTo(AppRoutes.errorPageView,arguments: FlutterErrorDetails(exception: error));
      // }
      ///You can log this as well:
      //FirebaseCrashlytics.instance.recordError(error, stackTrace);
    },
  );
}

/// Wraps the app and shows the PIN lock screen when the app resumes from background
/// if a PIN is set. Uses [_isLockScreenShowing] to avoid stacking multiple lock screens.
class AppLockLifecycleWrapper extends StatefulWidget {
  const AppLockLifecycleWrapper({super.key, required this.child});

  final Widget child;

  @override
  State<AppLockLifecycleWrapper> createState() =>
      _AppLockLifecycleWrapperState();
}

class _AppLockLifecycleWrapperState extends State<AppLockLifecycleWrapper>
    with WidgetsBindingObserver {
  bool _isLockScreenShowing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _showLockScreenIfNeeded();
    }
  }

  Future<void> _showLockScreenIfNeeded() async {
    if (_isLockScreenShowing) return;
    final hasPin = await SecureStorageService.hasPin();
    if (!hasPin) return;
    final navigator = NavigationService.navigatorKey.currentState;
    if (navigator == null) return;
    setState(() => _isLockScreenShowing = true);
    navigator.push<void>(
      MaterialPageRoute(
        builder:
            (ctx) => AppLockVerifyScreen(
              canCancel: false,
              title: 'Enter PIN',
              subtitle: 'Enter your PIN to unlock the app',
              onSuccess: () {
                if (mounted) setState(() => _isLockScreenShowing = false);
                navigator.pop();
              },
            ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AppLockLifecycleWrapper(
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (context) => VoiceSearchCubit()),
          BlocProvider(create: (context) => MapCubit()),
          BlocProvider(create: (context) => PropertyDetailCubit()),
          BlocProvider(create: (context) => WishListCubit()),
          BlocProvider(create: (context) => RentalPreferencesCubit()),
          BlocProvider<AuthCubit>(create: (_) => AuthCubit()),
          BlocProvider<ScheduleTourCubit>(create: (_) => ScheduleTourCubit()),
          BlocProvider<AddEventCubit>(create: (_) => AddEventCubit()),
          BlocProvider<ProfileCubit>(create: (_) => ProfileCubit()),
          BlocProvider<PersonalInformationCubit>(
            create: (_) => PersonalInformationCubit(),
          ),
          BlocProvider<TenantInformationCubit>(
            create: (_) => TenantInformationCubit(),
          ),
          BlocProvider<AddTenantPersonalInformation1Cubit>(
            create: (_) => AddTenantPersonalInformation1Cubit(),
          ),
          BlocProvider<CurrentResidenceCubit>(
            create: (_) => CurrentResidenceCubit(),
          ),
          BlocProvider<AccountDetailsCubit>(
            create: (_) => AccountDetailsCubit(),
          ),
          BlocProvider<VehiclesCubit>(create: (_) => VehiclesCubit()),
          BlocProvider<PetsCubit>(create: (_) => PetsCubit()),
          BlocProvider<DocumentsCubit>(create: (_) => DocumentsCubit()),
          BlocProvider<SourceOfIncomeCubit>(
            create: (_) => SourceOfIncomeCubit(),
          ),
          BlocProvider<AddTetantSourceOfIncomeCubit>(
            create: (_) => AddTetantSourceOfIncomeCubit(),
          ),
          BlocProvider<EventSchedulingCubit>(
            create: (_) => EventSchedulingCubit(),
          ),
          BlocProvider(create: (context) => IdentityCubit()),
          BlocProvider(create: (context) => EmergencyContactCubit()),
          BlocProvider(create: (context) => BankDetailsCubit()),
          BlocProvider(create: (context) => IntroductoryVideoCubit()),
          BlocProvider(create: (context) => ReferencesCubit()),
          BlocProvider(create: (context) => YourTourCubit()),
          BlocProvider(create: (context) => RoommateProfileCubit()),
          BlocProvider(create: (context) => AddPropertyCubit()),
          BlocProvider(create: (context) => ReserveCubit()),
          BlocProvider<NotificationSettingsCubit>(
            create: (_) => NotificationSettingsCubit(),
          ),
          BlocProvider<MediaSettingsCubit>(create: (_) => MediaSettingsCubit()),
          BlocProvider<LoginActivityCubit>(create: (_) => LoginActivityCubit()),
          BlocProvider<CreateDisputeCubit>(create: (_) => CreateDisputeCubit()),
          BlocProvider<SupportTicketCubit>(create: (_) => SupportTicketCubit()),
          BlocProvider<AccountDetailCubit>(create: (_) => AccountDetailCubit()),
          BlocProvider<ValidatePasswordCubit>(
            create: (_) => ValidatePasswordCubit(),
          ),
          BlocProvider<IncomingCallCubit>(create: (_) => IncomingCallCubit()),
          BlocProvider<ChatCubit>(create: (_) => ChatCubit()),
          BlocProvider<LocaleCubit>(create: (_) => LocaleCubit()),
        ],
        child: ScreenUtilInit(
          // designSize: const Size(360, 690),
          designSize: const Size(393, 852),
          minTextAdapt: true,
          splitScreenMode: true,
          // Use builder only if you need to use library outside ScreenUtilInit context
          builder: (_, child) {
            return GestureDetector(
              onTap: () {
                FocusManager.instance.primaryFocus?.unfocus();
              },
              child: StreamChatConfiguration(
                data: StreamChatConfigurationData(),
                child: StreamChatTheme(
                  data: StreamChatThemeData(),
                  child: BlocBuilder<LocaleCubit, Locale>(
                    builder: (context, locale) {
                      return MaterialApp(
                        useInheritedMediaQuery: true,
                        title: 'Revun',
                        theme: appThemeData,
                        debugShowCheckedModeBanner: false,
                        onGenerateRoute: AppPages.generateRoute,
                        initialRoute: AppRoutes.initialRoute,
                        navigatorKey: NavigationService.navigatorKey,
                        navigatorObservers: [NavigationService.routeObserver],
                        // Localization: active locale comes from LocaleCubit so
                        // the whole app rebuilds when the language changes.
                        locale: locale,
                        supportedLocales: AppLocales.supportedLocales,
                        localizationsDelegates:
                            AppLocalizations.localizationsDelegates,
                        // defaultTransition: Transition.fade,
                      );
                    },
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
