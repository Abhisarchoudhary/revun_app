import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rypm_app/app_pages/profile/cubit/profile_state.dart';
import 'package:rypm_app/routes/app_pages.dart';
import 'package:rypm_app/utils/navigation.dart';

class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit() : super(ProfileState());

  void clickedMyAccount() {
    NavigationService.navigateTo(AppRoutes.accountDetailsView);
  }

}
