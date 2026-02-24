class ValidatePasswordState {
  final bool isPasswordLoading;
  final String? errorMessage;
  final bool isSuccess;

  ValidatePasswordState({
    this.isPasswordLoading = false,
    this.errorMessage,
    this.isSuccess = false,
  });

  ValidatePasswordState copyWith({
    bool? isPasswordLoading,
    String? errorMessage,
    bool? isSuccess,
  }) {
    return ValidatePasswordState(
      isPasswordLoading: isPasswordLoading ?? this.isPasswordLoading,
      errorMessage: errorMessage,
      isSuccess: isSuccess ?? this.isSuccess,
    );
  }
}
