import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/common_widget/feature_onboarding_overlay.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';

class FeatureGuidesPage extends StatelessWidget {
  const FeatureGuidesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: "Feature Guides"),
      body: ListView(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        children: [
          _buildSection(context, 'Investments', [
            _GuideItem(
              title: 'Investments Guide',
              subtitle: 'Investments',
              pages: _investmentOnboardingPages(),
            ),
            _GuideItem(
              title: 'Wallet Guide',
              subtitle: 'Wallet, payments and transactions',
              pages: _walletOnboardingPages(),
            ),
          ]),
          _buildSection(context, 'Chat', [
            _GuideItem(
              title: 'Chat Guide',
              subtitle: 'Messages, calls & group chats',
              pages: _chatPages(),
            ),
          ]),
          _buildSection(context, 'Tours and Events', [
            _GuideItem(
              title: 'Tours Guide',
              subtitle: 'Browse, book & save tours',
              pages: _toursPages(),
            ),
            _GuideItem(
              title: 'Events Guide',
              subtitle: 'Browse, book & save events',
              pages: _eventsOnboardingPages(),
            ),
            _GuideItem(
              title: 'Schedule Tour Guide',
              subtitle: 'Schedule & manage your tours',
              pages: _scheduleTourPages(),
            ),
          ]),
          _buildSection(context, 'Offers & Leasing', [
            _GuideItem(
              title: 'Offers Guide',
              subtitle: 'Review, counter & sign offers',
              pages: _offersPages(),
            ),
            _GuideItem(
              title: 'Reserve Guide',
              subtitle: 'Make an offer & reserve a home',
              pages: _reservePages(),
            ),
          ]),
          _buildSection(context, 'My Stays', [
            _GuideItem(
              title: 'My Stays Guide',
              subtitle: 'Manage your stay & lease',
              pages: _myStaysPages(),
            ),
          ]),
          _buildSection(context, 'Maintenance', [
            _GuideItem(
              title: 'Maintenance Guide',
              subtitle: 'Submit & track maintenance requests',
              pages: _maintenancePages(),
            ),
          ]),
          _buildSection(context, 'Documents & Verification', [
            _GuideItem(
              title: 'Documents Vault Guide',
              subtitle: 'Upload & manage documents',
              pages: _documentsPages(),
            ),
            _GuideItem(
              title: 'Get Verified Guide',
              subtitle: 'Identity verification steps',
              pages: _getVerifiedPages(),
            ),
          ]),
          _buildSection(context, 'Roommates', [
            _GuideItem(
              title: 'Roommates Guide',
              subtitle: 'Find & manage roommates',
              pages: _roommatesPages(),
            ),
          ]),
          _buildSection(context, 'Settings', [
            _GuideItem(
              title: 'Settings Guide',
              subtitle: 'Help, feedback & disputes',
              pages: _settingsPages(),
            ),
          ]),
        ],
      ),
    );
  }

  Widget _buildSection(
    BuildContext context,
    String sectionTitle,
    List<_GuideItem> items,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(top: 16.h, bottom: 8.h),
          child: Text(
            sectionTitle,
            style: AppTextStyleSU.semiBold18(AppColors.primaryColor),
          ),
        ),
        ...items.map((item) => _buildGuideItem(context, item)),
        Divider(color: AppColors.lightText.withValues(alpha: 0.3)),
      ],
    );
  }

  Widget _buildGuideItem(BuildContext context, _GuideItem item) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder:
                (context) =>
                    OnboardingViewerPage(title: item.title, pages: item.pages),
          ),
        );
      },
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 12.h),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style: AppTextStyleSU.regular16(AppColors.primaryColor),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    item.subtitle,
                    style: AppTextStyleSU.regular14(AppColors.subTextColor2),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              size: 14,
              color: AppColors.primaryColor,
            ),
          ],
        ),
      ),
    );
  }

  // ─── Page Data ──────────────────────────────────────────────

  List<OnboardingPageData> _eventsOnboardingPages() {
    return [
      OnboardingPageData(
        title: 'Everything, Scheduled',
        description:
            'Update the event, reschedule if needed, or use directions and ride options to get there on time.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset(
            'assets/tutorial/events/1.png',
            fit: BoxFit.contain,
          ),
        ),
      ),
      OnboardingPageData(
        title: 'See Events on the Map',
        description:
            'View all your upcoming events by location, so you can plan where you’re going next.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset(
            'assets/tutorial/events/2.png',
            fit: BoxFit.contain,
          ),
        ),
      ),
      OnboardingPageData(
        title: 'Get There, Together',
        description:
            'See the route, share your location, and invite others so everyone arrives on time.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset(
            'assets/tutorial/events/3.png',
            fit: BoxFit.contain,
          ),
        ),
      ),
      OnboardingPageData(
        title: 'Safety Tools, Built In',
        description:
            'Quick access to help, recordings, and verification, so you feel confident during the tour.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset(
            'assets/tutorial/events/4.png',
            fit: BoxFit.contain,
          ),
        ),
      ),
      OnboardingPageData(
        title: 'Start Your Tour Safely',
        description:
            'Live arrival updates, property details, and a secure PIN to start once your agent arrives.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset(
            'assets/tutorial/events/5.png',
            fit: BoxFit.contain,
          ),
        ),
      ),
      OnboardingPageData(
        title: 'How Did This Event Go?',
        description:
            'Your feedback helps keep schedules accurate and events running smoothly.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset(
            'assets/tutorial/events/6.png',
            fit: BoxFit.contain,
          ),
        ),
      ),
    ];
  }

  List<OnboardingPageData> _walletOnboardingPages() {
    return [
      OnboardingPageData(
        title: 'Stay on Top of Your Payments',
        description:
            'See what you owe, what’s due, and stay on track without missing a payment.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset(
            'assets/tutorial/wallet/1.png',
            fit: BoxFit.contain,
          ),
        ),
      ),
      OnboardingPageData(
        title: 'Track Your Payments',
        description:
            'View your payment history, balances, and unpaid items at a glance.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset(
            'assets/tutorial/wallet/2.png',
            fit: BoxFit.contain,
          ),
        ),
      ),
      OnboardingPageData(
        title: 'Need a Little Flexibility?',
        description:
            'If eligible, manage payments with flexible options that fit your situation.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset(
            'assets/tutorial/wallet/3.png',
            fit: BoxFit.contain,
          ),
        ),
      ),
      OnboardingPageData(
        title: 'Send, Request, or Withdraw',
        description:
            'Use your wallet to send money, request payments, or withdraw funds securely.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset(
            'assets/tutorial/wallet/4.png',
            fit: BoxFit.contain,
          ),
        ),
      ),
      OnboardingPageData(
        title: 'Your Property Financial',
        description:
            'See how much you earned, what was spent, and what remains, updated in real time.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset(
            'assets/tutorial/wallet/5.png',
            fit: BoxFit.contain,
          ),
        ),
      ),
      OnboardingPageData(
        title: 'Pay Your Way',
        description:
            'Choose the payment method that works best for you, every time.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset(
            'assets/tutorial/wallet/6.png',
            fit: BoxFit.contain,
          ),
        ),
      ),
      OnboardingPageData(
        title: 'Receipts, Always Available',
        description:
            'Every payment is recorded, with clear receipts you can access anytime.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset(
            'assets/tutorial/wallet/7.png',
            fit: BoxFit.contain,
          ),
        ),
      ),
    ];
  }

  List<OnboardingPageData> _chatPages() {
    const assetPath = 'assets/tutorial/chat';
    return [
      OnboardingPageData(
        title: 'Chats In One Place',
        description:
            'Message agents, owners, tenants, or groups, right where the conversation belongs.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/1.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'Clear Conversations',
        description:
            'See messages, voice notes, and transcripts, all in one place.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/2.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'Connect & Talk',
        description:
            'Start chats, create groups, or schedule calls with the right people.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/3.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'Incoming Call',
        description:
            'Answer to start the conversation now, or decline and send a message instead.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/4.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'On a Call',
        description:
            'You\'re connected. Use the controls below to manage the call.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/5.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'Meet Together, All at Once',
        description:
            'Join group calls with owners, tenants, or roommates to connect before making decisions.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/6.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'Everything, Saved for Later',
        description:
            'Recordings and transcripts are always available, so you can review conversations anytime.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/7.png', fit: BoxFit.contain),
        ),
      ),
    ];
  }

  List<OnboardingPageData> _toursPages() {
    const assetPath = 'assets/tutorial/tours';
    return [
      OnboardingPageData(
        title: 'Like What You See',
        description: 'Like tours to get more homes that match your style.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/1.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'Book Tours Instantly',
        description:
            'Schedule a tour or reserve a unit while browsing through tours.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/2.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'Swipe To Discover',
        description:
            'Browse tours by swiping to explore available homes nearby.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/3.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'Share With Others',
        description:
            'Share tours with friends, family, or anyone helping you decide.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/4.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'Save Your Favorites',
        description: 'Save tours and organize them so you can come back later.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/5.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'Saved Tours & Homes',
        description: 'Keep all your saved tours and properties in one place.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/6.png', fit: BoxFit.contain),
        ),
      ),
    ];
  }

  List<OnboardingPageData> _scheduleTourPages() {
    const assetPath = 'assets/tutorial/schedule_tour';
    return [
      OnboardingPageData(
        title: 'How Would You Like to Tour?',
        description:
            'Choose between an in-person tour or a virtual tour, based on what works best for you.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/1.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'We\'ll Match You',
        description:
            'We\'ll match you with the right agent to make your tour smooth and easy.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/2.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'Pick a Date',
        description:
            'Select a date and time that works best for your schedule.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/3.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'Review Your Tour',
        description:
            'Review the location, time, and tour details before confirming your booking.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/4.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'Get There Together',
        description:
            'View directions, share your location, and stay coordinated so everyone arrives on time.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/5.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'Your Scheduled Tours',
        description:
            'View all your scheduled tours and easily reschedule or cancel if needed.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/6.png', fit: BoxFit.contain),
        ),
      ),
    ];
  }

  List<OnboardingPageData> _investmentOnboardingPages() {
    var assetPath = 'assets/tutorial/investments';

    return [
      OnboardingPageData(
        title: 'Your Investment, At a Glance',
        description:
            'See all your properties in one place. Track occupancy, activity, and performance.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/1.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'Edit Your Unit, Anytime',
        description:
            'Update your unit details, pricing, features, and information whenever you need.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/2.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'Scheduled Tours',
        description:
            'View upcoming showings, who is attending, and when each tour is happening.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/3.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'Offers & Approvals',
        description:
            'Review new offers, see their status, and respond before they expire.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/4.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'Maintenance Overview',
        description:
            'Track all maintenance requests by priority and status, from submission to completion.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/5.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'Your Financial Overview',
        description:
            'See how much you earned, what was spent, and what remains. Tap a month for details.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/6.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'Guarantee Your Rent',
        description:
            'Protect your rental income with coverage for missed rent and property damage.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/7.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'All Services in One Place',
        description:
            'Access property management, tenant placement, maintenance, insurance, and more.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/8.png', fit: BoxFit.contain),
        ),
      ),
    ];
  }

  List<OnboardingPageData> _offersPages() {
    const assetPath = 'assets/tutorial/offers';
    return [
      OnboardingPageData(
        title: 'Time-Sensitive Offers',
        description:
            'Review incoming offers, see key details, and respond before they expire.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/1.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'Review Offers',
        description:
            'Compare rent, move-in dates, and terms side by side to make an informed decision.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/2.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'Lease Info Organized',
        description:
            'View tenant details, occupants, and documents in one clear place.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/3.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'Decline or Counter',
        description:
            'Decline an offer or send a counter with updated rent, terms, or dates.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/4.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'Counter an Offer',
        description:
            'Adjust rent, move-in date, or conditions and send a counter offer instantly.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/5.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'Flexible Signature',
        description:
            'Sign electronically using a secure and legally valid digital signature.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/6.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'Signing the Deal',
        description:
            'Once accepted, all parties can review and sign digitally in one flow.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/7.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'Review Government ID',
        description:
            'Confirm tenant identity with verified government-issued ID.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/8.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'ID Verification',
        description:
            'ID details are checked for accuracy and authenticity, matching extraction.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/9.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'Review Credit Report',
        description:
            'Review the tenant\'s credit score to assess financial reliability.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/10.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'Rental Protection',
        description:
            'Protect your property, income, and peace of mind with rental protection.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/11.png', fit: BoxFit.contain),
        ),
      ),
    ];
  }

  List<OnboardingPageData> _reservePages() {
    const assetPath = 'assets/tutorial/reserve';
    return [
      OnboardingPageData(
        title: 'Make Your Offer',
        description:
            'Choose the monthly rent you\'d like to offer for this home.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/1.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'Add Your Income',
        description:
            'Share your income details so the owner can review your offer confidently.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/2.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'Manage Occupants',
        description:
            'Add everyone who will be living in the home and manage their details.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/3.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'Add Occupants You Like',
        description:
            'Include roommates or occupants you\'ve already matched with.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/4.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'Offer Details In One Place',
        description:
            'Review your offer details, occupants, and key information before submitting.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/5.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'Sign Your Offer',
        description:
            'Sign digitally to confirm and submit your offer securely.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/6.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'Lease Details in One Place',
        description:
            'View lease terms, deposits, and next steps once your offer is accepted.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/7.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'You\'re in Control',
        description:
            'Place an offer with confidence. You can cancel or change your offer before it\'s accepted.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/8.png', fit: BoxFit.contain),
        ),
      ),
    ];
  }

  List<OnboardingPageData> _myStaysPages() {
    const assetPath = 'assets/tutorial/stays';
    return [
      OnboardingPageData(
        title: 'Track Your Stay',
        description:
            'See your current stay, offers, and move-out status all in one place.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/1.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'Your Home, Managed Digitally',
        description:
            'Access your lease details, tenants, and home information from one screen.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/2.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'Easy Documentation',
        description:
            'View and download your lease documents, utilities, and important files anytime.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/3.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'Financial Overview',
        description:
            'See your payments, deposits, charges, and transaction history clearly.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/4.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'Maintenance Overview',
        description:
            'View all your maintenance requests and track their status from start to finish.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/5.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'Move-Out Notice',
        description:
            'Give notice and follow simple steps for a smooth move-out process.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/6.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'All Services at Your Fingertips',
        description:
            'Access maintenance, insurance, and other helpful services in one place.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/7.png', fit: BoxFit.contain),
        ),
      ),
    ];
  }

  List<OnboardingPageData> _documentsPages() {
    const assetPath = 'assets/tutorial/documents_vault';
    return [
      OnboardingPageData(
        title: 'Your Secure Digital Safe',
        description:
            'All your rental documents in one secure place. Everything is encrypted and easy to access.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/1.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'Upload Docs',
        description:
            'Upload documents using your camera, photo library, or files. Clear steps to help guide you.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/2.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'Choose How To Verify',
        description:
            'Select the document type you want to upload to get verified quickly and securely.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/3.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'Simple Identity Verification',
        description:
            'Upload a government ID to confirm your identity and build trust with property owners.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/4.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'ID Verification',
        description:
            'Your ID is checked for accuracy, validity, and matching details to ensure everything is correct.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/5.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'Built-In Credit Report',
        description:
            'View your credit report instantly. Your score and details are securely pulled.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/6.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'Proof of Income Made Easy',
        description:
            'Verify your income once and reuse it for future rental applications with one click.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/7.png', fit: BoxFit.contain),
        ),
      ),
    ];
  }

  List<OnboardingPageData> _getVerifiedPages() {
    const assetPath = 'assets/tutorial/get_verified';
    return [
      OnboardingPageData(
        title: 'Verify Your Identity',
        description:
            'Verification helps keep our community safe and allows you to access all features in the app.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/1.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'Upload Your ID',
        description:
            'Choose your ID type and take a clear photo. We\'ll guide you step by step.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/2.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'Take a Selfie',
        description:
            'Take a quick selfie so we can confirm it matches your ID.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/3.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'Verification Check',
        description:
            'Your ID and selfie are securely checked for accuracy and authenticity.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/4.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'You\'re Verified',
        description:
            'Your identity is confirmed. You\'re now ready to use the app and move forward with confidence.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/5.png', fit: BoxFit.contain),
        ),
      ),
    ];
  }

  List<OnboardingPageData> _roommatesPages() {
    const assetPath = 'assets/tutorial/roommates';
    return [
      OnboardingPageData(
        title: 'Find The Right Roommate',
        description:
            'Browse verified profiles to find someone who fits your lifestyle and living needs.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/1.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'Match, Manage & Connect',
        description:
            'Match with compatible roommates and manage invites, chats, and connections in one place.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/2.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'Set Your Preferences',
        description:
            'Choose what matters to you. Work schedule, lifestyle, and sleep habits.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/3.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'Swipe To Find Your Match',
        description:
            'Swipe through verified profiles to discover potential roommates.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/4.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'Get to Know Your Roommate',
        description:
            'View profiles, habits, and preferences before deciding to connect.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/5.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'Manage Roommate Invites',
        description:
            'Review invites and accept or decline matches with one tap.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/6.png', fit: BoxFit.contain),
        ),
      ),
    ];
  }

  List<OnboardingPageData> _maintenancePages() {
    const assetPath = 'assets/tutorial/tenant_maintenance';
    return [
      OnboardingPageData(
        title: 'Maintenance Overview',
        description:
            'View all your maintenance requests and track their status from start to finish.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/1.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'Tell Us What\'s Wrong',
        description:
            'Describe the issue and add photos or video. AI reviews your request and routes it correctly.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/2.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'We Review Your Request',
        description:
            'Your request is reviewed automatically to understand the issue and urgency.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/3.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'Scope of Work',
        description:
            'See what work is needed, estimated time, and any important details before scheduling.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/4.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'Schedule a Technician',
        description:
            'Choose a time that works for you and book the technician easily.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/5.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'On the Way',
        description:
            'Track the technician\'s route and share your location so everyone arrives on time.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/6.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'After the Work Is Done',
        description:
            'Review before-and-after photos and notes once the issue is resolved.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/7.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'Rate the Service',
        description:
            'Review before-and-after photos and notes once the issue is resolved.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/8.png', fit: BoxFit.contain),
        ),
      ),
    ];
  }

  List<OnboardingPageData> _settingsPages() {
    const assetPath = 'assets/tutorial/settings';
    return [
      OnboardingPageData(
        title: 'Get instant help',
        description:
            'You can get the answers to your questions instantly through FAQs.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/1.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'One step at a time',
        description:
            'Our guided FAQs will help you solve any problems you have on app.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/2.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'Your feedback is important',
        description:
            'We conduct occasional feedback surveys to understand your needs & problems.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/3.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'Personalized help',
        description:
            'Get help from our customer care team on any questions you have.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/4.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'Disputes are resolved',
        description:
            'Resolving disputes is extremely important to us. Feel free to lodge one & we will back you!',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/5.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'Track your case',
        description:
            'Everything you need to know about your dispute case, status, case ID, case manager, and more.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('$assetPath/6.png', fit: BoxFit.contain),
        ),
      ),
    ];
  }
}

class _GuideItem {
  final String title;
  final String subtitle;
  final List<OnboardingPageData> pages;

  const _GuideItem({
    required this.title,
    required this.subtitle,
    required this.pages,
  });
}
