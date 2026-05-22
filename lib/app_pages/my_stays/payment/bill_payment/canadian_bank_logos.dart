import 'package:revun/app_pages/my_stays/payment/bill_payment/bill_payment_models.dart';

class CanadianBankLogos {
  static const List<CanadianBank> defaultBanks = [
    CanadianBank(
      id: 'rbc',
      name: 'Royal Bank of Canada (RBC)',
      logoAsset: 'assets/images/rbc_bank.png',
    ),
    CanadianBank(
      id: 'nbc',
      name: 'National Bank of Canada',
      logoAsset: 'assets/images/nbc_bank.png',
    ),
    CanadianBank(
      id: 'cibc',
      name: 'Canadian Imperial Bank of Commerce (CIBC)',
      logoAsset: 'assets/images/cibc_bank.png',
    ),
    CanadianBank(
      id: 'cwb',
      name: 'Canadian Western Bank',
      logoAsset: 'assets/images/cwb_bank.png',
    ),
    CanadianBank(
      id: 'laurentian',
      name: 'Laurentian Bank of Canada',
      logoAsset: 'assets/images/laurentian_bank.png',
    ),
    CanadianBank(
      id: 'bns',
      name: 'Bank of Nova Scotia (Scotiabank)',
      logoAsset: 'assets/images/bns_bank.png',
    ),
  ];
}
