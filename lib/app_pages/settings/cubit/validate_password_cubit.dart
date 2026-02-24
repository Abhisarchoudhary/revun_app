import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rypm_app/api/api_service/tenant_account_service.dart';
import 'package:rypm_app/app_pages/settings/cubit/validate_password_state.dart';

class ValidatePasswordCubit extends Cubit<ValidatePasswordState> {
  ValidatePasswordCubit() : super(ValidatePasswordState());

  Future<bool> validatePassword(String password) async {
    if (password.isEmpty) {
      emit(state.copyWith(errorMessage: 'Please enter your password'));
      return false;
    }

    emit(state.copyWith(isPasswordLoading: true, errorMessage: null));
    print('validatePassword----- ${state.isPasswordLoading}');
    try {
      final response = await TenantAccountService.validatePassword(password);
      print('response----- $response');
      if (response != null && response['success'] == true) {
        print("response----- ${response['success']}");
        final status = response['success'] == true;
        final message = response['message'] as String?;
        if (status) {
          emit(
            state.copyWith(
              isPasswordLoading: false,
              isSuccess: true,
              errorMessage: null,
            ),
          );
          return true;
        } else {
          emit(
            state.copyWith(
              isPasswordLoading: false,
              errorMessage: message ?? 'Invalid password',
            ),
          );
          print('validatePassword----- ${state.isPasswordLoading}');
          return false;
        }
      } else {
        emit(
          state.copyWith(
            isPasswordLoading: false,
            errorMessage: 'Something went wrong. Please try again.',
          ),
        );
        return false;
      }
    } catch (e) {
      emit(
        state.copyWith(
          isPasswordLoading: false,
          errorMessage: 'Something went wrong. Please try again.',
        ),
      );
      return false;
    }
  }

  void clearError() {
    emit(state.copyWith(errorMessage: null));
  }
}
