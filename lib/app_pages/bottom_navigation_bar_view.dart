import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rypm_app/app_pages/auth/cubit/auth_cubit.dart';
import 'package:rypm_app/app_pages/chat/cubit/chat/chat_cubit.dart';

import 'package:rypm_app/app_pages/chat/chat_view.dart';
import 'package:rypm_app/app_pages/my_investments/services/services_view.dart';
import 'package:rypm_app/app_pages/my_investments/tours/tours_view.dart';
import 'package:rypm_app/app_pages/profile/profile_view.dart';
import 'package:rypm_app/app_pages/properties/cubit/map_cubit.dart';
import 'package:rypm_app/app_pages/properties/cubit/map_state.dart';
import 'package:rypm_app/app_pages/properties/properties_view.dart';
import 'package:rypm_app/common_widget/compare_bottom_selection.dart';
import 'package:rypm_app/common_widget/custom_bottom_navbar_widget.dart';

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
  @override
  void initState() {
    _currentPageIndex = widget.initialIndex ?? 0;
    pagesList.addAll(
      widget.pages ??
          [
            PropertiesView(),
            ServicesView(showAppBar: false),
            ToursView(showAppBar: false),
            ChatView(),
            ProfileView(),
          ],
    );
    context.read<AuthCubit>().getMeData();
    super.initState();

    if (widget.onPageLoadDialog != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        showDialog(
          context: context,
          builder: widget.onPageLoadDialog!,
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      lazy: false,
      create: (context) => ChatCubit()..initializeChat(context),
      child: SafeArea(
        top: false,
        bottom: false,
        child: Scaffold(
          resizeToAvoidBottomInset: false,
          body: Stack(
            children: [
              pagesList[_currentPageIndex],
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
            ],
          ),
        ),
      ),
    );
  }
}
