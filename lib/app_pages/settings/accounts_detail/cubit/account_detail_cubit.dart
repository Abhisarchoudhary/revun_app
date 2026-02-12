import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rypm_app/api/api_service/auth_services.dart';
import 'package:rypm_app/app_pages/settings/accounts_detail/cubit/account_detail_state.dart';

class AccountDetailCubit extends Cubit<AccountDetailState> {
  AccountDetailCubit() : super(AccountDetailState());

  Future<void> fetchAccountData() async {
    emit(state.copyWith(isLoading: true));
    try {
      final response = await AuthServices.getMe();
      if (response != null && response.data != null) {
        emit(state.copyWith(userData: response.data, isLoading: false));
      } else {
        emit(state.copyWith(isLoading: false));
      }
    } catch (e) {
      emit(state.copyWith(isLoading: false));
      rethrow;
    }
  }
}
