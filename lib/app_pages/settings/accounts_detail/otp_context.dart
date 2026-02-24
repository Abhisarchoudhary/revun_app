/// Context for CommonOtpPage - determines which cubit and flow to use.
enum OtpContext {
  signupEmail,
  signupPhone,
  changeEmail,
  changePhone,
  changeRecoveryPhone,
}

extension OtpContextX on OtpContext {
  bool get isAccountChange =>
      this == OtpContext.changeEmail ||
      this == OtpContext.changePhone ||
      this == OtpContext.changeRecoveryPhone;
  bool get isSignup => this == OtpContext.signupEmail || this == OtpContext.signupPhone;
}
