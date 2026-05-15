import 'package:rypm_app/common_widget/common_content_page.dart';
import 'package:flutter/material.dart';

class TermsOfUseScreen extends StatelessWidget {
  const TermsOfUseScreen({super.key});

  static final List<ContentBlock> _blocks = [
    SubheadingBlock('1. The Agreement'),
    ParagraphBlock(
      'By using Revun, you\'re joining the Royal York community. If you don\'t agree to these '
      'rules, please don\'t use the app.',
    ),
    SpacerBlock(8),

    SubheadingBlock('2. How Revun Works'),
    ParagraphBlock(
      'We provide the technology to help Tenants, Owners, and Agents connect.',
    ),
    BulletBlock(
      label: 'Important',
      text:
          'While we facilitate the paperwork, the Lease is a legal contract between the '
          'Owner and Tenant. Revun is the platform, not the landlord (unless we are the '
          'property manager of record).',
    ),
    SpacerBlock(8),

    SubheadingBlock('3. Your Account'),
    BulletBlock(label: 'Be Honest', text: 'Use your real name and info.'),
    BulletBlock(
      label: 'Be Secure',
      text:
          'Don\'t share your password. You are responsible for what happens on your account.',
    ),
    BulletBlock(
      label: 'Verification',
      text:
          'We may pause your account if we can\'t verify your ID. Safety first.',
    ),
    SpacerBlock(8),

    SubheadingBlock('4. Payments & The "No Surprises" Rule'),
    BulletBlock(
      label: 'Tools',
      text:
          'We use Stripe and Plaid. By linking your bank, you\'re giving us the go-ahead '
          'to move money for rent or repairs.',
    ),
    BulletBlock(
      label: 'Fees',
      text: 'Any fees will be shown clearly before you hit "Pay."',
    ),
    BulletBlock(
      label: 'Failed Payments',
      text:
          'If a payment bounces (NSF), you\'ll be responsible for the bank fee and a '
          'small administrative fee.',
    ),
    SpacerBlock(8),

    SubheadingBlock('5. Our Community Rules'),
    ParagraphBlock('To keep Revun a professional space, you agree not to:'),
    SpacerBlock(4),
    BulletBlock(
      text:
          'Discriminate against anyone based on race, religion, or family status.',
    ),
    BulletBlock(text: 'Use Chat features to harass or threaten.'),
    BulletBlock(
      text: 'Upload fake property videos or misleading listing data.',
    ),
    BulletBlock(text: 'Try to "go around" the app to avoid management fees.'),
    SpacerBlock(8),

    SubheadingBlock('6. What We Aren\'t Responsible For'),
    ParagraphBlock('Technology isn\'t perfect. We aren\'t liable for:'),
    SpacerBlock(4),
    BulletBlock(
      text: 'Disputes between a landlord and tenant (those go to the LTB).',
    ),
    BulletBlock(text: 'Minor app glitches or temporary maintenance downtime.'),
    BulletBlock(
      text:
          'The quality of work done by an independent contractor, though we do our '
          'best to screen them.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return CommonContentPage(
      appBarTitle: 'Terms of use',
      title: 'Terms of use',
      blocks: _blocks,
    );
  }
}
