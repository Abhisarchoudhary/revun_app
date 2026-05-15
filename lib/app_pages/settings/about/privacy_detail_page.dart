import 'package:rypm_app/common_widget/common_content_page.dart';
import 'package:flutter/material.dart';

class PrivacyCookiesScreen extends StatelessWidget {
  final String? sectionTitle;
  const PrivacyCookiesScreen({super.key, this.sectionTitle});

  static final Map<String, List<ContentBlock>> _sections = {
    'Scope and Who This Policy Applies To': [
      ParagraphBlock(
        'This Privacy Policy applies to any individual or entity that accesses the Revun platform. '
        'Because Revun is a comprehensive real estate ecosystem, the way we handle your data depends '
        'on your specific role within our community.',
      ),
      BulletBlock(
        label: 'Consumers',
        text:
            'This includes tenants, prospective renters, buyers, and sellers who use Revun to '
            'discover properties, submit applications, and manage their living experiences.',
      ),
      BulletBlock(
        label: 'Professional Users',
        text:
            'This includes property owners, leasing agents, property managers (such as RYPM), '
            'maintenance providers, and brokerage staff who use our SaaS tools to facilitate '
            'transactions and manage their portfolios.',
      ),
      BulletBlock(
        label: 'Affiliates and Partners',
        text:
            'This includes third-party property management companies that partner with Revun to '
            'offer our platform to their own customers, as well as vendors and service providers '
            'integrated into our marketplace.',
      ),
      SpacerBlock(4),
      ParagraphBlock(
        'By using Revun, you are engaging with a platform designed for connectivity. This means '
        'that data often flows between different users—for example, from a tenant to a property '
        'manager—to fulfill the core purpose of a real estate transaction.',
      ),
    ],

    'The Information We Collect': [
      ParagraphBlock(
        'We collect information that identifies you or relates to your activity on the platform. '
        'We gather this data in three primary ways: directly from your input, automatically through '
        'your use of the platform, and occasionally from third-party sources.',
      ),
      ParagraphBlock(
        'Information You Provide to Us When you create an account, verify your identity, or interact '
        'with our marketplace, you provide us with personal details. This includes basic contact '
        'information like your name, email, and phone number. For tenants and buyers, this may '
        'extend to sensitive "Renter Passport" data, such as income verification, immigration status, '
        'and employment history required for lease applications. For professional users and owners, '
        'we collect property details, bank account identifiers for fund disbursements, and '
        'professional licensing information.',
      ),
      ParagraphBlock(
        'Information Collected Automatically As you navigate the Revun ecosystem, we automatically '
        'collect technical data to improve your experience and secure our platform. This includes '
        'your IP address, device type, browser settings, and approximate location. We also track '
        'how you interact with our features—such as which properties you "swipe" on or which '
        'AI-assisted summaries you view—to personalize our recommendations and optimize our '
        'software performance.',
      ),
      ParagraphBlock(
        'Information from Third Parties To maintain a high-trust environment, we may receive '
        'information about you from third-party services. This includes identity verification '
        'results, credit reports (when authorized by you for applications), and data from our '
        'integrated partners or real estate boards (IDX/MLS) regarding property listings and '
        'transaction histories.',
      ),
    ],

    'How We Use Your Information': [
      ParagraphBlock(
        'Revun does not just store data; we use it to power a more efficient real estate experience. '
        'Our use of your information is governed by the need to fulfill our contract with you, '
        'comply with legal obligations, and pursue our legitimate business interests.',
      ),
      ParagraphBlock(
        'Providing and Improving the Ecosystem First and foremost, we use your data to run the '
        'platform. This means processing your rent payments through our secure wallet, routing '
        'maintenance requests to the right providers, and facilitating "Match" features between '
        'roommates. As a SaaS provider, we also use this data to help our partner property '
        'management companies manage their own customer relationships effectively within our '
        'infrastructure.',
      ),
      ParagraphBlock(
        'Personalization and AI Insights We use your activity data and AI-assisted workflows to '
        'provide a more intuitive experience. Our AI may analyze your uploaded media to help '
        'generate maintenance descriptions or summarize call transcripts to ensure you don\'t miss '
        'key lease terms. These insights are designed to save you time and provide clarity, never '
        'to make autonomous legal or financial decisions without human oversight.',
      ),
      ParagraphBlock(
        'Communication and Safety We use your contact information to keep you informed about your '
        'account, such as payment reminders or tour confirmations. We also use data to protect the '
        'Revun community—verifying identities to prevent fraud, monitoring for platform misuse, and '
        'ensuring that all participants in our marketplace meet the high standards of safety '
        'required for residential real estate.',
      ),
    ],

    'Data Sharing Within the Revun Ecosystem': [
      ParagraphBlock(
        'Real estate is a collaborative industry, and the Revun platform is designed to connect '
        'you with the people and services needed to manage your home. We do not sell your personal '
        'information to "data brokers"; instead, we share data specifically to facilitate the '
        'services you use or to improve the platform\'s performance.',
      ),
      ParagraphBlock(
        'Sharing with Affiliates and Property Partners Because Revun operates as a SaaS provider, '
        'we provide technology to various property management companies and professional partners. '
        'When you apply for a lease or interact with a listing, your data is shared with the '
        'specific Property Manager or Owner responsible for that property. Additionally, within the '
        'Revun family of companies (including our internal management teams like RYPM), we share '
        'information to ensure that your "Renter Passport" follows you seamlessly, allowing you to '
        'move between different properties or services without re-entering your data every time.',
      ),
      ParagraphBlock(
        'Service Providers and Third-Party Integrations We rely on trusted vendors to power '
        'specific parts of our ecosystem. This includes secure payment processors who handle your '
        'rent, identity verification services that protect our community, and cloud storage '
        'providers who keep your Document Vault safe. These partners are contractually obligated '
        'to handle your data with the same level of care that we do and are only permitted to use '
        'your information for the specific tasks we have assigned to them. Legal and Regulatory '
        'Disclosures In certain situations, we may be required to share information with government '
        'authorities, real estate regulators (such as RECO), or law enforcement. This occurs '
        'primarily to comply with legal obligations, such as anti-fraud regulations, or to protect '
        'the safety and rights of our users and the public.',
      ),
    ],

    'Marketing, Upselling, and Partner Offers': [
      ParagraphBlock(
        'Revun is built to be a one-stop-shop for your living experience. To provide the most '
        'value, we may use the information we\'ve collected to introduce you to services that '
        'complement your stay or your investment.',
      ),
      ParagraphBlock(
        'Personalized Recommendations and Ecosystem Growth We want to help you find the right '
        'tools at the right time. If you are a tenant, we might highlight tenant insurance options '
        'or moving services that align with your move-in date. If you are an owner, we may suggest '
        'portfolio management tools or maintenance upgrades. These recommendations are based on '
        'your activity within the platform and are designed to provide convenience and cost-savings '
        'within the Revun ecosystem.',
      ),
      ParagraphBlock(
        'Partner Offers and Your Choice Occasionally, we partner with third-party companies to '
        'offer services like specialized financing, smart-home technology, or local utility setups. '
        'We only share your contact information with these partners if we have a legitimate '
        'business reason or your explicit consent, depending on the nature of the offer.',
      ),
      ParagraphBlock(
        'Staying in Control of Your Inbox You are always in the driver\'s seat. While we must send '
        'you "operational" messages—like rent receipts, maintenance updates, or legal notices—you '
        'can opt out of our promotional or marketing emails at any time through your account '
        'settings. We aim to ensure that every piece of communication you receive from Revun or '
        'our partners is relevant and valuable to your journey.',
      ),
    ],

    'Our Legal Bases for Processing Data': [
      ParagraphBlock(
        'Transparency means being clear about why we have the right to handle your data. Under '
        'global privacy standards, Revun processes your information based on a few key legal '
        'foundations:',
      ),
      BulletBlock(
        label: 'Contractual Necessity',
        text:
            'Most of the data we process is required to fulfill our agreement with you. For '
            'example, we cannot process your lease application or manage your payments without '
            'using your personal and financial information.',
      ),
      BulletBlock(
        label: 'Consent',
        text:
            'For certain activities, such as sending you specific marketing offers or recording '
            'a video call for a property tour, we will ask for your clear and informed consent '
            'before proceeding.',
      ),
      BulletBlock(
        label: 'Legitimate Interests',
        text:
            'We process data to improve our platform, prevent fraud, and ensure the security of '
            'our users. This includes analyzing usage patterns to make our "Swipe" feature faster '
            'or using AI to help summarize maintenance issues. We only do this when our business '
            'interests do not outweigh your fundamental privacy rights.',
      ),
      BulletBlock(
        label: 'Legal Obligation',
        text:
            'As a platform involved in real estate and financial transactions, we are often '
            'required by law to collect and retain certain records for tax, audit, and regulatory '
            'compliance purposes.',
      ),
    ],

    'AI-Assisted Features and Automated Insights': [
      ParagraphBlock(
        'Revun uses artificial intelligence to make the complex world of real estate more '
        'manageable. Our AI systems act as a digital assistant, helping you organize information '
        'and move through workflows faster.',
      ),
      ParagraphBlock(
        'For tenants, this might mean AI-generated summaries of property tours or "match" scores '
        'that help you find compatible roommates based on shared habits. For property managers and '
        'owners using our SaaS tools, AI helps flag urgent maintenance issues from photos or '
        'analyzes market data to suggest optimal rent prices. We use these technologies to provide '
        'you with insights that would be difficult to gather manually, ultimately saving you time '
        'and reducing friction.',
      ),
      ParagraphBlock(
        'It is important to note that while our AI provides recommendations and summaries, it does '
        'not make final, binding legal or financial decisions on its own. Whether it\'s approving '
        'a lease or a maintenance quote, a human—either you or your property manager—always has '
        'the final say. We view AI as a tool to empower your judgment, not replace it.',
      ),
    ],

    'Communications, Calls, and Recordings': [
      ParagraphBlock(
        'Effective communication is the heartbeat of the Revun ecosystem. To ensure clarity and '
        'safety, certain interactions on the platform—including voice and video calls for property '
        'tours—may be recorded and transcribed.',
      ),
      ParagraphBlock(
        'We provide these recording features for several key reasons. First, they serve as a '
        'reliable record of what was discussed, allowing you to revisit details about a property\'s '
        'condition or lease terms without relying on memory alone. Second, they are a critical '
        'safety feature; having a record of in-person or virtual tours protects both the visitor '
        'and the host. Finally, we use these recordings for quality assurance to ensure that our '
        'service standards and those of our partner companies are being met.',
      ),
      ParagraphBlock(
        'Transparency is our priority. You will always receive a clear notification before a '
        'recording begins, and we only record where we have a legal basis or your explicit consent '
        'to do so. These files are treated as highly sensitive data, with restricted access and '
        'strict auditing to ensure they are only used for the purposes described here.',
      ),
    ],

    'Data Retention and Deletion': [
      ParagraphBlock(
        'We don\'t believe in holding onto your data forever. We retain your information only for '
        'as long as it is necessary to provide you with the Revun experience, meet our legal '
        'obligations, or resolve disputes.',
      ),
      ParagraphBlock(
        'Because Revun is designed to be a lifelong "Renter Passport," we may keep your profile '
        'and document vault active as long as you have an account with us, so you don\'t have to '
        'start from scratch every time you move. However, if you decide to leave the Revun '
        'ecosystem, we will begin the process of deleting or anonymizing your personal information, '
        'unless we are legally required to keep it—for example, to comply with real estate '
        'record-keeping laws or tax regulations.',
      ),
      ParagraphBlock(
        'The length of time we keep data varies depending on its type. For example, a chat message '
        'about a maintenance request might be kept for the duration of your lease plus a standard '
        'period for legal protection, while technical log data is typically cleared much sooner. '
        'Our goal is to balance the convenience of a persistent digital identity with the privacy '
        'of knowing your data isn\'t sitting on a server indefinitely.',
      ),
    ],

    'Data Security and Safeguards': [
      ParagraphBlock(
        'We take our responsibility to protect your data as seriously as we take the security of '
        'your home. Revun employs a "defense-in-depth" strategy, combining industry-standard '
        'technical measures with strict internal protocols. All sensitive information—especially '
        'the documents in your Vault and your financial details—is encrypted both while it is '
        'traveling to us and while it is stored on our secure servers.',
      ),
      ParagraphBlock(
        'Beyond encryption, we use role-based access controls, meaning that even within Revun, '
        'only the specific team members who need to see your information to help you (such as a '
        'support agent or a compliance officer) are granted access. We also monitor our systems '
        'around the clock for potential threats and conduct regular security audits to stay ahead '
        'of evolving risks. While no platform can guarantee absolute security, our goal is to '
        'ensure that your digital life at Revun is shielded by the same level of care you expect '
        'from a premium financial institution.',
      ),
    ],

    'Your Rights and Choices': [
      ParagraphBlock(
        'We believe that you should always be the ultimate owner of your information. Depending on '
        'where you live, you have specific legal rights regarding your personal data, and Revun is '
        'committed to honoring them regardless of your location.',
      ),
      ParagraphBlock(
        'You have the right to request a copy of the personal information we hold about you, and '
        'if you find any inaccuracies—such as an outdated employment record or an old phone '
        'number—you can ask us to correct them. You also have the right to request that we delete '
        'your data or restrict how we use it in certain circumstances. Furthermore, you can '
        'withdraw your consent for marketing or non-essential data processing at any time through '
        'your account settings. We provide these tools not just to comply with the law, but to '
        'empower you to manage your digital footprint within our ecosystem with total confidence.',
      ),
    ],

    'International Data Transfers': [
      ParagraphBlock(
        'Revun is a global platform designed to connect people across borders, whether you are a '
        'property owner living abroad or a tenant moving to a new country. Because our '
        'infrastructure is global, your information may be processed and stored in countries '
        'outside of where you live. When we move your data across international lines, we ensure '
        'that it is handled with the same high level of protection described in this policy. We '
        'use specialized legal agreements and recognized safeguards to ensure that our partners '
        'and affiliates in other regions respect your privacy rights and follow our strict security '
        'standards. No matter where your data travels, the "Revun Standard" of privacy follows it.',
      ),
    ],

    'Children\'s Privacy': [
      ParagraphBlock(
        'Revun is a platform designed for adults navigating the professional worlds of real estate, '
        'property management, and financial planning. Our services are not intended for, nor do we '
        'knowingly collect personal information from, individuals under the age of 18. We recognize '
        'the importance of protecting the privacy of minors in the digital space. If we become '
        'aware that a child has provided us with personal information without verifiable parental '
        'consent, we will take immediate steps to delete that information and terminate any '
        'associated account. If you believe we might have any information from or about a child '
        'under 18, please reach out to our privacy team so we can address it promptly.',
      ),
    ],

    'Changes to This Policy': [
      ParagraphBlock(
        'As Revun grows and our ecosystem evolves, we will occasionally update this Privacy Policy '
        'to reflect new features, changes in the law, or shifts in our business practices. When we '
        'make a significant change—such as a new way we share data within our SaaS platform or a '
        'change in our AI capabilities—we won\'t just bury it in the text. We will notify you '
        'through the Revun app or via the email address associated with your account. We encourage '
        'you to review this policy periodically so you stay informed about how we are protecting '
        'your information. Your continued use of Revun after an update constitutes your '
        'acknowledgment of the changes, ensuring our community moves forward together with a '
        'shared understanding of privacy.',
      ),
    ],

    'Contact and Privacy Governance': [
      ParagraphBlock(
        'Privacy at Revun isn\'t just a legal requirement; it\'s a core part of our company '
        'governance. We maintain internal oversight to ensure that every new feature—from group '
        'chats to automated transcripts—is built with "Privacy by Design." If you have questions '
        'about how your data is handled, wish to exercise your rights, or have feedback on how we '
        'can make our policies clearer, our dedicated privacy team is ready to listen. You can '
        'reach us through the "Help" section of the app or via our official support channels. We '
        'are committed to responding to your inquiries transparently and working with you to '
        'resolve any concerns regarding your digital life on our platform.',
      ),
    ],

    'Real Estate Brokerage and Regulated Services': [
      ParagraphBlock(
        'Revun is a technology platform that supports the modern real estate industry by providing '
        'the infrastructure for licensed brokerages and agents to serve their clients. It is '
        'important to distinguish between the technology we provide and the professional services '
        'offered by these third parties.',
      ),
      ParagraphBlock(
        'Unless explicitly identified otherwise, Revun operates as a software provider and not as '
        'a real estate brokerage. The licensed brokerages and agents who use our platform—including '
        'our affiliated partners like RYPM—are independently responsible for their professional '
        'conduct, fiduciary duties, and compliance with local real estate laws. When you work with '
        'a professional through Revun, your relationship with that brokerage is governed by their '
        'specific professional standards, even though our platform facilitates your communications, '
        'documents, and payments.',
      ),
    ],

    'Professional Regulatory Standards (RECO & Provincial Compliance)': [
      ParagraphBlock(
        'In the real estate world, data isn\'t just about convenience; it\'s a matter of legal '
        'record. We have designed Revun to support the strict regulatory requirements of bodies '
        'like the Real Estate Council of Ontario (RECO) and other provincial regulators.',
      ),
      ParagraphBlock(
        'Because of these professional obligations, we process and store certain information to '
        'help brokerages meet their legal duties. This includes maintaining detailed transaction '
        'records, verifying the licensing status of professionals on the platform, and supporting '
        'mandatory audits or regulatory inquiries. By using Revun, you acknowledge that your '
        'transaction data and communications with agents may be retained for longer periods than '
        'standard chat data to ensure that both you and your agent remain in full compliance with '
        'the consumer protection laws that govern the real estate industry.',
      ),
    ],

    'Public Listing Data (IDX, MLS, and Property Information)': [
      ParagraphBlock(
        'To help you discover your next home, Revun displays property listings from a variety of '
        'authorized sources, including the Multiple Listing Service (MLS) and Internet Data '
        'Exchange (IDX) feeds. This data—which includes property photos, descriptions, and '
        'historical pricing—is provided to us through licenses with real estate boards and '
        'data providers.',
      ),
      ParagraphBlock(
        'We use this information solely to facilitate your search and provide market insights. It '
        'is important to understand that while we strive for total accuracy, listing data is deemed '
        'reliable but not guaranteed, as it is provided by third parties. For our professional '
        'users, the use of this data is strictly regulated to prevent unauthorized scraping or '
        'unsolicited marketing. Our goal is to maintain a high-quality, transparent marketplace '
        'where listing information is used only to help you make informed decisions about where '
        'you want to live.',
      ),
      ParagraphBlock(
        'This next batch addresses the "Professional" side of the platform—what happens when your '
        'activity turns into a formal real estate transaction. Because Revun is a SaaS platform '
        'that powers other brokerages, these sections ensure that the legal paperwork is handled '
        'with high-level integrity.',
      ),
    ],

    'Real Estate Transaction and Client Data': [
      ParagraphBlock(
        'When you move from "browsing" a property to making an "Offer to Lease" or signing a '
        'contract, the information we collect becomes more formalized. In these moments, Revun '
        'acts as a secure bridge between you and the professional brokerage representing '
        'the property.',
      ),
      ParagraphBlock(
        'To facilitate a transaction, we collect and process specific "Client Data" on behalf of '
        'the brokerage, such as your legal name, proof of identity, financial statements, and the '
        'details of your offer. This data is handled with a heightened level of sensitivity because '
        'it forms the basis of a legal contract. While Revun provides the technology to capture and '
        'organize this information, it is ultimately shared with the Brokerage or Property Manager '
        'to allow them to fulfill their professional duties to you. We ensure that this data is '
        'only accessible to the specific professionals involved in your transaction, maintaining '
        'the privacy of your most sensitive financial and legal documents.',
      ),
    ],

    'Recordkeeping, Audits, and Regulatory Requests': [
      ParagraphBlock(
        'Real estate is one of the most strictly regulated industries because it involves your '
        'home and your money. To protect consumers, provincial regulators (like RECO) require '
        'brokerages to maintain meticulous records of every transaction and interaction.',
      ),
      ParagraphBlock(
        'Revun is built to support this transparency. We store records of your communications, '
        'offers, and signed documents to ensure that the brokerages using our platform can meet '
        'their "supervisory" obligations. This means that if a regulator conducts an audit or if '
        'there is a legal dispute regarding a transaction, the necessary records are preserved and '
        'verifiable. While we always advocate for your privacy, we also prioritize the integrity '
        'of the real estate market, ensuring that every deal handled through Revun is fair, '
        'transparent, and legally sound.',
      ),
    ],

    'Data Retention for Brokerage Records': [
      ParagraphBlock(
        'One of the most common questions we get is: "If I delete my account, is my data gone?" '
        'While we aim to delete as much personal data as possible when you leave, the law requires '
        'us to handle real estate transaction records differently.',
      ),
      ParagraphBlock(
        'Because of mandatory "Record Retention" laws, certain information related to a completed '
        'or attempted lease or sale must be kept for a specific period—often between six and seven '
        'years, depending on your local jurisdiction. This ensures that a legal "paper trail" '
        'exists for tax, audit, and regulatory purposes. Even if you close your Revun account, '
        'these specific transaction records will be securely archived and "frozen" until the legal '
        'retention period expires. We do this not to keep tabs on you, but to ensure that both you '
        'and the professionals you worked with remain protected and compliant with the law.',
      ),
    ],

    'Connecting You with Experts: Leads and Referrals': [
      ParagraphBlock(
        'At its core, Revun is a matchmaking ecosystem designed to connect consumers with the right '
        'properties and the right professionals. When you express interest in a listing or request '
        'a service—such as a property tour or a financial consultation—we may "route" your '
        'information as a professional lead. This means that your contact details and specific '
        'interests are shared with a licensed brokerage, a property manager, or a trusted partner '
        'who can fulfill your request.',
      ),
      ParagraphBlock(
        'We facilitate these connections to ensure you receive a prompt and professional response. '
        'These partners are chosen based on their ability to provide the services you\'ve asked '
        'for, whether that\'s a local real estate agent who knows the neighborhood or a maintenance '
        'provider who can handle a repair. By facilitating these introductions, Revun helps bridge '
        'the gap between your digital search and the real-world expertise needed to secure your '
        'next home.',
      ),
    ],

    'Unified Marketing and the Revun Ecosystem': [
      ParagraphBlock(
        'Revun is built to provide a seamless journey from the moment you start looking for a home '
        'to the day you move in and beyond. To achieve this, we may use the data collected during '
        'your search or transaction to suggest complementary services that add value to your '
        'experience. For example, if you are in the process of signing a lease, we might introduce '
        'you to partners offering competitive tenant insurance, professional movers, or smart-home '
        'utility setups.',
      ),
      ParagraphBlock(
        'These "ecosystem upsells" are designed to save you the time and effort of sourcing these '
        'services independently. We believe that a connected home experience is a better one, but '
        'we also believe in your right to choose. We only share lead data for these services in '
        'accordance with your preferences and applicable marketing laws, ensuring that the offers '
        'you receive are relevant, helpful, and never overwhelming.',
      ),
    ],

    'Understanding Our Role: Professional Disclaimer': [
      ParagraphBlock(
        'As you navigate our platform, it is important to understand the boundary between Revun\'s '
        'technology and professional real estate representation. Revun provides the "digital '
        'playground"—the software, communication tools, and data infrastructure—but we do not '
        'provide legal, financial, or real estate advice.',
      ),
      ParagraphBlock(
        'Unless explicitly stated, Revun is not your real estate broker or your landlord. Each '
        'brokerage and property management company operating on our platform is an independent '
        'business responsible for its own client relationships and professional conduct. While we '
        'work hard to ensure that only high-quality partners use our tools, Revun does not '
        'supervise the day-to-day actions of independent agents or managers. Our role is to '
        'provide the best possible technology to empower these professionals to serve you better, '
        'while the professional responsibility for your transaction remains with the licensed '
        'individuals you choose to work with.',
      ),
    ],

    'Appendices': [
      SubheadingBlock('Appendix A: Brokerage Terms Of Use'),
      ParagraphBlock(
        'These terms apply to every professional user—brokers, agents, and staff—who uses Revun '
        'to conduct business. By using our tools, professional users agree to maintain the highest '
        'standards of accuracy in their listings and to use client data exclusively for the purpose '
        'of facilitating transactions. We prohibit the export of data for unauthorized marketing or '
        'the scraping of platform insights for external use. Professional users remain solely '
        'responsible for their compliance with local real estate laws (such as REBBA in Ontario) '
        'and for the supervision of their own registrants.',
      ),
      SpacerBlock(8),
      SubheadingBlock('Appendix B: IDX And Listing Data Policy'),
      ParagraphBlock(
        'The property data displayed on Revun is a vital resource for our community. This data is '
        'provided under strict licenses from MLS systems and real estate boards. Users are '
        'permitted to view and use this information for personal property searches but are strictly '
        'prohibited from copying, downloading, or redistributing listing data for commercial '
        'purposes. While we work to ensure that listing statuses are updated in real-time, all '
        'listing data is "deemed reliable but not guaranteed," and users should verify critical '
        'details with their representing agent.',
      ),
      SpacerBlock(8),
      SubheadingBlock('Appendix C: Data Processing Addendum (DPA)'),
      ParagraphBlock(
        'For our SaaS partners, Revun acts as a "Data Processor." This means we handle data '
        'according to the instructions provided by the brokerage (the "Data Controller"). This '
        'addendum ensures that our processing activities—such as generating reports, managing '
        'payments, or storing chat logs—meet the security and privacy requirements of modern data '
        'protection laws. We commit to notifying our partners of any security incidents and '
        'assisting them in fulfilling any requests from their clients regarding data access '
        'or deletion.',
      ),
      SpacerBlock(8),
      SubheadingBlock('Appendix D: RECO And Regional Compliance'),
      ParagraphBlock(
        'For our users in Ontario, Revun is specifically configured to support the requirements of '
        'the Real Estate Council of Ontario (RECO). This includes the specialized retention of '
        '"Offers to Lease," the logging of disclosure acknowledgements, and the maintenance of '
        'audit trails for communications between agents and clients. We recognize the heightened '
        'sensitivity of real estate data in this jurisdiction and provide the tools necessary for '
        'brokerages to meet their mandatory supervisory and record-keeping duties under '
        'provincial law.',
      ),
    ],
  };

  @override
  Widget build(BuildContext context) {
    final title = sectionTitle ?? 'Privacy & Cookies';
    final blocks =
        _sections[title] ??
        [
          ParagraphBlock(
            'Detailed information about "$title" will be available soon.',
          ),
        ];

    return CommonContentPage(
      appBarTitle: 'Privacy & Cookies',
      title: title,
      blocks: blocks,
    );
  }
}
