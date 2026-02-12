import 'package:rypm_app/models/me_model.dart';

class AccountDetailState {
  final bool isLoading;
  final MeData? userData;

  AccountDetailState({
    this.isLoading = false,
    this.userData,
  });

  AccountDetailState copyWith({
    bool? isLoading,
    MeData? userData,
  }) {
    return AccountDetailState(
      isLoading: isLoading ?? this.isLoading,
      userData: userData ?? this.userData,
    );
  }
}
