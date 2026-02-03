class BankDetailsData {
  final String accountHolderName;
  final String bankName;
  final String institutionNumber;
  final String transitNumber;
  final String accountNumber;
  final String? directDepositForm; // optional
  final String branchAddress;

  BankDetailsData({
    required this.accountHolderName,
    required this.bankName,
    required this.institutionNumber,
    required this.transitNumber,
    required this.accountNumber,
    this.directDepositForm,
    required this.branchAddress,
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {
      "account_holder_name": accountHolderName,
      "bank_name": bankName,
      "institution_number": institutionNumber,
      "transit_number": transitNumber,
      "account_number": accountNumber,
      "branch_address": branchAddress,
    };

    if (directDepositForm != null) {
      data["direct_deposit_form"] = directDepositForm;
    }

    return data;
  }

}

class BankDetailsModel {
  final String type;
  final BankDetailsData data;

  BankDetailsModel({required this.type, required this.data});

  Map<String, dynamic> toJson() {
    return {
      "type": type,
      "data": data.toJson(),
    };
  }
}
