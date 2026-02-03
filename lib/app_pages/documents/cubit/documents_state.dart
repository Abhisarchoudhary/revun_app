import 'package:flutter/material.dart';
import 'package:rypm_app/theme/app_colors.dart';

// Wrapper class to handle explicit null values in copyWith
class NullableValue<T> {
  final T? value;
  const NullableValue(this.value);
}

enum DocumentStatus {
  required('Required', AppColors.errorColor),
  pendingVerification('Pending Verification', AppColors.lightText),
  verified('Verified', AppColors.verifyColor),
  rejected('Rejected', AppColors.errorColor);

  final String name;
  final Color color;

  const DocumentStatus(this.name, this.color);
}

enum GovernmentDocumentType {
  canadianId('Canadian ID'),
  secondaryId('Secondary ID');

  final String name;

  const GovernmentDocumentType(this.name);
}

class DocumentsState {
  final GovernmentIds? governmentIds;
  final List<PayStubsDocs>? payStubsDocsList;
  final List<VehicleDocs>? vehicleDocsList;
  final List<IncomeVerification>? incomeVerificationList;
  final List<BankStatements>? bankStatementsList;
  final DirectDepositForm? directDepositForm;
  final ImmigrationDocument? immigrationDocument;
  final bool? isLoading;
  final String selectedCountry;
  final String selectedCountryFlag;
  final int selectedIdCardIndex;
  final String immigrationSelectedCountry;
  final String immigrationSelectedCountryFlag;
  final int immigrationSelectedIdCardIndex;

  DocumentsState({
    this.governmentIds,
    this.payStubsDocsList,
    this.vehicleDocsList,
    this.incomeVerificationList,
    this.bankStatementsList,
    this.directDepositForm,
    this.immigrationDocument,
    this.isLoading,
    this.selectedCountry = '',
    this.selectedCountryFlag = '',
    this.selectedIdCardIndex = -1,
    this.immigrationSelectedCountry = '',
    this.immigrationSelectedCountryFlag = '',
    this.immigrationSelectedIdCardIndex = -1,
  });

  DocumentsState copyWith({
    GovernmentIds? governmentIds,
    List<PayStubsDocs>? payStubsDocsList,
    List<VehicleDocs>? vehicleDocsList,
    List<IncomeVerification>? incomeVerificationList,
    List<BankStatements>? bankStatementsList,
    DirectDepositForm? directDepositForm,
    ImmigrationDocument? immigrationDocument,
    bool? isLoading,
    String? selectedCountry,
    String? selectedCountryFlag,
    int? selectedIdCardIndex,
    String? immigrationSelectedCountry,
    String? immigrationSelectedCountryFlag,
    int? immigrationSelectedIdCardIndex,
  }) {
    return DocumentsState(
      governmentIds: governmentIds ?? this.governmentIds,
      payStubsDocsList: payStubsDocsList ?? this.payStubsDocsList,
      vehicleDocsList: vehicleDocsList ?? this.vehicleDocsList,
      incomeVerificationList:
          incomeVerificationList ?? this.incomeVerificationList,
      bankStatementsList: bankStatementsList ?? this.bankStatementsList,
      directDepositForm: directDepositForm ?? this.directDepositForm,
      immigrationDocument: immigrationDocument ?? this.immigrationDocument,
      isLoading: isLoading ?? this.isLoading,
      selectedCountry: selectedCountry ?? this.selectedCountry,
      selectedCountryFlag: selectedCountryFlag ?? this.selectedCountryFlag,
      selectedIdCardIndex: selectedIdCardIndex ?? this.selectedIdCardIndex,
      immigrationSelectedCountry:
          immigrationSelectedCountry ?? this.immigrationSelectedCountry,
      immigrationSelectedCountryFlag:
          immigrationSelectedCountryFlag ?? this.immigrationSelectedCountryFlag,
      immigrationSelectedIdCardIndex:
          immigrationSelectedIdCardIndex ?? this.immigrationSelectedIdCardIndex,
    );
  }
}

class PayStubsDocs {
  final int id;
  final String? title;
  final String? payStubs1;
  final String? payStubs2;
  final String? payStubs3;

  PayStubsDocs({
    this.title,
    this.payStubs1,
    this.payStubs2,
    this.payStubs3,
    required this.id,
  });

  PayStubsDocs copyWith({
    int? id,
    NullableValue<String>? title,
    NullableValue<String>? payStubs1,
    NullableValue<String>? payStubs2,
    NullableValue<String>? payStubs3,
  }) {
    return PayStubsDocs(
      id: id ?? this.id,
      title: title != null ? title.value : this.title,
      payStubs1: payStubs1 != null ? payStubs1.value : this.payStubs1,
      payStubs2: payStubs2 != null ? payStubs2.value : this.payStubs2,
      payStubs3: payStubs3 != null ? payStubs3.value : this.payStubs3,
    );
  }

  @override
  String toString() {
    return 'PayStubsDocs{'
        ' title: $title,'
        ' payStubs1: $payStubs1,'
        ' payStubs2: $payStubs2,'
        ' payStubs3: $payStubs3'
        '}';
  }
}

class VehicleDocs {
  final int id;
  final String? make;
  final String? numberPlate;
  final String? vehicleDoc;

  VehicleDocs({this.make, this.numberPlate, this.vehicleDoc, required this.id});

  VehicleDocs copyWith({
    int? id,
    NullableValue<String>? make,
    NullableValue<String>? numberPlate,
    NullableValue<String>? vehicleDoc,
  }) {
    return VehicleDocs(
      id: id ?? this.id,
      make: make != null ? make.value : this.make,
      numberPlate: numberPlate != null ? numberPlate.value : this.numberPlate,
      vehicleDoc: vehicleDoc != null ? vehicleDoc.value : this.vehicleDoc,
    );
  }

  @override
  String toString() {
    return 'VehicleDocs{'
        ' make: $make,'
        ' numberPlate: $numberPlate,'
        ' vehicleDoc: $vehicleDoc'
        '}';
  }
}

class IncomeVerification {
  final int id;
  final String? title;
  final String? incomeVerificationDoc;

  IncomeVerification({
    this.title,
    this.incomeVerificationDoc,
    required this.id,
  });

  IncomeVerification copyWith({
    int? id,
    NullableValue<String>? title,
    NullableValue<String>? incomeVerificatitonDoc,
  }) {
    return IncomeVerification(
      id: id ?? this.id,
      title: title != null ? title.value : this.title,
      incomeVerificationDoc:
          incomeVerificatitonDoc != null
              ? incomeVerificatitonDoc.value
              : incomeVerificationDoc,
    );
  }

  @override
  String toString() {
    return 'IncomeVerification{'
        ' title: $title,'
        ' incomeVerificationDoc: $incomeVerificationDoc'
        '}';
  }
}

class BankStatements {
  final int id;
  final String? title;
  final String? bankStatementDoc;

  BankStatements({this.title, this.bankStatementDoc, required this.id});

  BankStatements copyWith({
    int? id,
    NullableValue<String>? title,
    NullableValue<String>? bankStatementDoc,
  }) {
    return BankStatements(
      id: id ?? this.id,
      title: title != null ? title.value : this.title,
      bankStatementDoc:
          bankStatementDoc != null
              ? bankStatementDoc.value
              : this.bankStatementDoc,
    );
  }

  @override
  String toString() {
    return 'BankStatements{'
        ' title: $title,'
        ' bankStatementDoc: $bankStatementDoc'
        '}';
  }
}

class DirectDepositForm {
  final int id;
  final String? title;
  final String? directDepositFormDoc;

  DirectDepositForm({this.title, this.directDepositFormDoc, required this.id});

  DirectDepositForm copyWith({
    int? id,
    NullableValue<String>? title,
    NullableValue<String>? directDepositFormDoc,
  }) {
    return DirectDepositForm(
      id: id ?? this.id,
      title: title != null ? title.value : this.title,
      directDepositFormDoc:
          directDepositFormDoc != null
              ? directDepositFormDoc.value
              : this.directDepositFormDoc,
    );
  }

  @override
  String toString() {
    return 'DirectDepositForm{'
        ' title: $title,'
        ' directDepositFormDoc: $directDepositFormDoc'
        '}';
  }
}

class ImmigrationDocument {
  final int id;
  final String? title;
  final String? immigrationDoc;

  ImmigrationDocument({this.title, this.immigrationDoc, required this.id});

  ImmigrationDocument copyWith({
    int? id,
    NullableValue<String>? title,
    NullableValue<String>? immigrationDoc,
  }) {
    return ImmigrationDocument(
      id: id ?? this.id,
      title: title != null ? title.value : this.title,
      immigrationDoc:
          immigrationDoc != null ? immigrationDoc.value : this.immigrationDoc,
    );
  }

  @override
  String toString() {
    return 'ImmigrationDocument{'
        ' title: $title,'
        ' immigrationDoc: $immigrationDoc'
        '}';
  }
}

class GovernmentIds {
  final String? canadianIdFront;
  final String? canadianIdBack;
  final String? secondaryIdFront;
  final String? secondaryIdBack;

  GovernmentIds({
    this.canadianIdFront,
    this.canadianIdBack,
    this.secondaryIdFront,
    this.secondaryIdBack,
  });

  GovernmentIds copyWith({
    NullableValue<String>? canadianIdFront,
    NullableValue<String>? canadianIdBack,
    NullableValue<String>? secondaryIdFront,
    NullableValue<String>? secondaryIdBack,
  }) {
    return GovernmentIds(
      canadianIdFront:
          canadianIdFront != null
              ? canadianIdFront.value
              : this.canadianIdFront,
      canadianIdBack:
          canadianIdBack != null ? canadianIdBack.value : this.canadianIdBack,
      secondaryIdFront:
          secondaryIdFront != null
              ? secondaryIdFront.value
              : this.secondaryIdFront,
      secondaryIdBack:
          secondaryIdBack != null
              ? secondaryIdBack.value
              : this.secondaryIdBack,
    );
  }

  @override
  String toString() {
    return 'GovernmentIds{'
        ' canadianIdFront: $canadianIdFront,'
        ' canadianIdBack: $canadianIdBack,'
        ' secondaryIdFront: $secondaryIdFront,'
        ' secondaryIdBack: $secondaryIdBack'
        '}';
  }
}
