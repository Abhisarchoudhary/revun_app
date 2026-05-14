import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:revun/app_pages/profile/cubit/profile_state.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/utils/navigation.dart';

class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit() : super(ProfileState());

  void clickedMyAccount() {
    NavigationService.navigateTo(AppRoutes.accountDetailsView);
  }

}
