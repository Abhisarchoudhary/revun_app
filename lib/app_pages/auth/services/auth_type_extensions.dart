
import '../cubit/auth_state.dart';

extension AuthTypeHelpers on AuthType {
  bool get isEmailSignup =>
      this == AuthType.signupWithEmail || this == AuthType.googleSignup;

  bool get isLogin =>
      this == AuthType.loginWithMobile ||
          this == AuthType.loginWithEmail;

  bool get requiresOTP =>
      this == AuthType.signupWithEmail ||
          this == AuthType.googleSignup ||
          this == AuthType.loginWithMobile;

  bool get isEditableField =>
      this == AuthType.signupWithEmail ||
          this == AuthType.googleSignup;
}
