import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rypm_app/app_pages/invite_tenant/cubit/addtetants_sourceincome_state.dart';
import 'package:rypm_app/app_pages/invite_tenant/pages/add_tenants/addtetants_sourceincome_step2.dart';
import 'package:rypm_app/theme/app_colors.dart';

import '../../../routes/app_pages.dart';
import '../../../utils/navigation.dart';
import '../../../common_widget/app_common_bullet_dialog.dart';

class AddTetantSourceOfIncomeCubit extends Cubit<AddTetantSourceOfIncomeState> {
  AddTetantSourceOfIncomeCubit() : super(AddTetantSourceOfIncomeState());

  void init() {
    emit(
      AddTetantSourceOfIncomeState(
        occupationList: occupationList,
        serviceProviderList: serviceProviderList,
        governmentProgramList: governmentProgramsList,
        // Clear all form fields
        sourceOfIncomeType: null,
        monthlyIncome: null,
        occupation: null,
        serviceProvider: null,
        governmentProgram: null,
        phoneNumber: null,
        phoneErrorText: null,
        countryCode: null,
        startDate: null,
      ),
    );
  }

  void onPhoneChanged(
    String phoneNumber, {
    required bool isButtonEnabled,
    required String? showError,
    required String? countryCode,
  }) {
    emit(
      state.copyWith(
        phoneNumber: phoneNumber,
        phoneErrorText: showError,
        countryCode: countryCode,
      ),
    );
  }

  void AddTetantselectSourceOfIncome(
    AddTetantSourceOfIncomeType? AddTetantsourceIncomeType,
  ) {
    emit(
      state.copyWith(
        sourceOfIncomeType: AddTetantsourceIncomeType,
        monthlyIncome: null,
        occupation: null,
        serviceProvider: null,
        governmentProgram: null,
        phoneNumber: null,
        phoneErrorText: null,
        countryCode: null,
      ),
    );
  }

  void clearSelectedSource() {
    emit(
      AddTetantSourceOfIncomeState(
        occupationList: occupationList,
        serviceProviderList: serviceProviderList,
        governmentProgramList: governmentProgramsList,
        sourceOfIncomeList: state.sourceOfIncomeList,
      ),
    );
  }

  void onCurrentRoleChanged(String value) {
    emit(state.copyWith(currentRole: value));
  }

  void selectOccupation(String? value) {
    emit(state.copyWith(occupation: value));
  }

  void selectServiceProvider(String? value) {
    emit(state.copyWith(serviceProvider: value));
  }

  void selectgovernmentProgram(String? value) {
    emit(state.copyWith(governmentProgram: value));
  }

  void onEmployerChanged(String? value) {
    emit(state.copyWith(employer: value));
  }

  void onNameChanged(String? value) {
    emit(state.copyWith(manager: value));
  }

  void onSchoolNameChanged(String? value) {
    emit(state.copyWith(schoolName: value));
  }

  void onCountryCodeChanged(String? value) {
    emit(state.copyWith(countryCode: value));
  }

  void onEmailChanged(String email) {
    final isValid = _isValidEmail(email);
    emit(state.copyWith(email: email, isEmailValid: isValid));
  }

  bool _isValidEmail(String email) {
    final emailRegex = RegExp(r'^[\w-\.+]+@([\w-]+\.)+[\w-]{2,}$');
    return emailRegex.hasMatch(email);
  }

  void onStartDateChanged(DateTime? value) {
    emit(state.copyWith(startDate: value));
  }

  void onMonthlyIncomeChanged(String? value) {
    final cleaned = value?.replaceAll(RegExp(r'[^\d]'), '');
    emit(state.copyWith(monthlyIncome: cleaned));
  }

  void onNextButton1Pressed() {
    // Navigate to the detailed view where users can fill in all the information
    NavigationService.navigateTo(AppRoutes.AddtetantssourceOfIncomeView2);
  }

  void addAdditionalButtonClicked(BuildContext context) {
    state.copyWith(
      sourceOfIncomeList: [
        ...state.sourceOfIncomeList ?? [],
        AddTetantSourceOfIncomeData(
          sourceOfIncomeType: state.sourceOfIncomeType!,
          countryCode: state.countryCode,
          phoneNumber: state.phoneNumber,
          email: state.email,
          occupation: state.occupation,
          serviceProvider: state.serviceProvider,
          governmentProgram: state.governmentProgram,
          employer: state.employer,
          manager: state.manager,
          schoolName: state.schoolName,
          startDate: state.startDate,
          monthlyIncome: state.monthlyIncome,
          currentRole: state.currentRole,
        ),
      ],
    );
    if (state.sourceOfIncomeType == AddTetantSourceOfIncomeType.employed) {
      Navigator.pop(context);
    }
    clearSelectedSource();
  }

  void onNextButton2Pressed() {
    // For self-employed users, show bottom sheet instead of navigating to third page
    if (state.sourceOfIncomeType == AddTetantSourceOfIncomeType.selfEmployed) {
      // This will be handled in the UI layer to show bottom sheet
      return;
    }

    // For other income types, navigate to the third page for additional information
    NavigationService.navigateTo(AppRoutes.sourceOfIncomeView3);
  }

  void onNextButton3Pressed() {
    // Save the current source of income data
    emit(
      state.copyWith(
        sourceOfIncomeList: [
          ...state.sourceOfIncomeList ?? [],
          AddTetantSourceOfIncomeData(
            sourceOfIncomeType: state.sourceOfIncomeType!,
            countryCode: state.countryCode,
            phoneNumber: state.phoneNumber,
            email: state.email,
            occupation: state.occupation,
            serviceProvider: state.serviceProvider,
            governmentProgram: state.governmentProgram,
            employer: state.employer,
            manager: state.manager,
            schoolName: state.schoolName,
            startDate: state.startDate,
            monthlyIncome: state.monthlyIncome,
            currentRole: state.currentRole,
          ),
        ],
      ),
    );

    // Show dialog asking about additional tax and government benefits
    // This will be handled in the UI layer
  }

  void showAdditionalIncomeDialog(BuildContext context) {
    showDialog(
      context: context,
      builder:
          (_) => AppCommonBulletDialog(
            title: "Have you included all your tax and government benefits?",
            description:
                "To ensure an accurate assessment, please check that you've added the following if applicable:",
            bulletPoints: [
              "Any Provincial or Territorial Benefits (e.g., Ontario Trillium Benefit)",
              "Canada Child Benefit (CCB)",
              "Canada Workers Benefit (CWB)",
              "Climate Action Incentive Payment (CAIP)",
              "Disability Tax Credit (DTC)",
              "Employment Insurance (EI) benefits",
              "GST/HST Credit",
              "Old Age Security (OAS) / Guaranteed Income Supplement (GIS)",
            ],
            primaryButtonText: "add additional income",
            secondaryButtonText: "Skip",
            onPrimaryPressed: () {
              Navigator.pop(context); // Close the dialog
              // Navigate to step 2 with Government Assistance pre-selected
              context
                  .read<AddTetantSourceOfIncomeCubit>()
                  .AddTetantselectSourceOfIncome(
                    AddTetantSourceOfIncomeType.governmentAssistance,
                  );
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder:
                      (context) => AddTetantStep2SourceOfIncomeView(
                        showStepIndicator: true,
                      ),
                ),
              );
            },
            onSecondaryPressed: () {
              Navigator.pop(context); // Close the dialog
              Navigator.of(context).pop(); // Go back to previous screen
              // Navigate to the next screen
              // NavigationService.navigateTo(AppRoutes.referencesView);
            },
          ),
    );
  }

  void selectStartDate(BuildContext context) {
    showDatePicker(
      context: context,
      initialDate: state.startDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            primaryColor: AppColors.primaryColor,
            colorScheme: ColorScheme.light(primary: AppColors.primaryColor),
            buttonTheme: ButtonThemeData(textTheme: ButtonTextTheme.primary),
          ),
          child: child!,
        );
      },
    ).then((selectedDate) {
      if (selectedDate != null) {
        emit(state.copyWith(startDate: selectedDate));
      }
    });
  }
}

List<String> serviceProviderList = [
  'Professional Services',
  'Trade & Contracting',
  'E-commerce',
  'Real Estate',
  'Marketing & Media',
  'Health & Wellness',
  'Transportation',
  'Tech & IT',
  'Creative Services',
];

List<String> governmentProgramsList = [
  'Assistive Devices Program (ADP)',
  'Canada Pension Plan',
  'Canada Child Benefit (CCB)',
  'Canada Workers Benefit (CWB)',
  'CPP Disability (CCP-D)',
  'Employment Insurance (EI)',
  'Guaranteed Income Supplement (GIS)',
  'Indigenous Services Canada Income Assistance',
  'Legal Aid Ontario Support',
  'ODSP (Ontario Disability Support Program)',
  'Old Age Security (OAS)',
  'Ontario Child Benefit (OCB)',
  'Ontario Guaranteed Annual Income System',
  'Ontario Works (OW)',
  'Parental Leave Benefit',
  'Resettlement Assistance Program (For newcomers or refugees)',
  'Social Assistance (General/Welfare)',
  'Utility Relief (LEAP Program Or Ontario Energy Support Program - OESP)',
  'Non Insured Health Benefits (NHB) Program',
  'Veterans Affairs Benefits',
];

List<String> occupationList = [
  'Accountant',
  'Actor',
  'Actuary',
  'Administrative Assistant',
  'Advertising Executive',
  'Advertising Manager',
  'Aerospace Engineer',
  'Agricultural Engineer',
  'Agronomist',
  'Air Traffic Controller',
  'Aircraft Engineer',
  'Aircraft Technician',
  'Airline Pilot',
  'Alarm Installer',
  'Alchemist',
  'Analyst',
  'Animator',
  'Animal Behaviorist',
  'Animal Caretaker',
  'Animal Nutritionist',
  'Animal Technician',
  'Anthropologist',
  'App Developer',
  'Archaeologist',
  'Architect',
  'Art Curator',
  'Art Director',
  'Art Therapist',
  'Artist',
  'Assembler',
  'Athletic Trainer',
  'Attorney',
  'Auditor',
  'Author',
  'Auto Mechanic',
  'Bailiff',
  'Baker',
  'Bank Branch Manager',
  'Banker',
  'Barber',
  'Barista',
  'Barrel Maker',
  'Behavioral Therapist',
  'Biochemist',
  'Biological Technician',
  'Biologist',
  'Bioinformatics Specialist',
  'Blacksmith',
  'Blaster',
  'Blogger',
  'Bookkeeper',
  'Botanist',
  'Brand Ambassador',
  'Builder',
  'Building Inspector',
  'Business Analyst',
  'Business Development Representative',
  'Butcher',
  'Cabinet Maker',
  'Career Coach',
  'Carpenter',
  'Cardiologist',
  'Cartographer',
  'Chef',
  'Chef de Partie',
  'Chemical Engineer',
  'Chemical Technician',
  'Chemist',
  'Chiropractor',
  'Childcare Provider',
  'Chief Marketing Officer',
  'Choreographer',
  'Civil Engineer',
  'Claims Adjuster',
  'Clothing Designer',
  'Cloud Architect',
  'Coach',
  'Commercial Pilot',
  'Commercial Real Estate Agent',
  'Construction Manager',
  'Consultant',
  'Content Creator',
  'Copy Editor',
  'Copywriter',
  'Corporate Trainer',
  'Cost Accounting Specialist',
  'Costume Designer',
  'Court Reporter',
  'Courier',
  'Cryptocurrency Analyst',
  'Curator',
  'Customer Service Representative',
  'Customer Success Manager',
  'Cybersecurity Consultant',
  'Dance Instructor',
  'Data Analyst',
  'Data Entry Clerk',
  'Data Privacy Officer',
  'Data Privacy Specialist',
  'Database Administrator',
  'Debt Collection Specialist',
  'Dental Assistant',
  'Dental Hygienist',
  'Dentist',
  'Designer',
  'Dietitian',
  'Digital Content Manager',
  'Digital Marketing Specialist',
  'Director',
  'E-commerce Manager',
  'Economist',
  'Editor',
  'Electric Power Systems Engineer',
  'Electrician',
  'Emergency Medical Technician (EMT)',
  'Entertainment Lawyer',
  'Environmental Consultant',
  'Environmental Health Specialist',
  'Environmental Scientist',
  'Estate Planner',
  'Event Coordinator',
  'Event Photographer',
  'Executive Assistant',
  'Executive Coach',
  'Family Therapist',
  'Fashion Designer',
  'Fashion Merchandiser',
  'Fashion Model',
  'Fashion Stylist',
  'Federal Agent',
  'Film Director',
  'Film Editor',
  'Fine Artist',
  'Fire Inspector',
  'Firefighter',
  'Fitness Trainer',
  'Flight Attendant',
  'Florist',
  'Food Scientist',
  'Forensic Investigator',
  'Forester',
  'Freelance Writer',
  'Freight Coordinator',
  'Funeral Director',
  'Funeral Service Manager',
  'Fundraiser',
  'Genetic Counselor',
  'Geographer',
  'Geologist',
  'Graphic Designer',
  'Graphic Illustrator',
  'Growth Hacker',
  'Hair Stylist',
  'Health & Wellness Coach',
  'Health Coach',
  'Health Educator',
  'Health Inspector',
  'Historian',
  'Home Health Aide',
  'Hotel Concierge',
  'Hotel Manager',
  'Human Resources Manager',
  'Humanitarian Worker',
  'Immigration Consultant',
  'Industrial Designer',
  'Industrial Engineer',
  'Information Systems Manager',
  'Insurance Agent',
  'Insurance Broker',
  'Insurance Underwriter',
  'Interior Designer',
  'Interior Stylist',
  'Interpreter',
  'Investment Analyst',
  'IT Auditor',
  'IT Specialist',
  'Journalist',
  'Judge',
  'Laboratory Technician',
  'Landscaper',
  'Legal Advisor',
  'Legal Secretary',
  'Librarian',
  'Life Coach',
  'Logistician',
  'Logistics Coordinator',
  'Machine Learning Engineer',
  'Machine Operator',
  'Management Consultant',
  'Marine Engineer',
  'Market Research Analyst',
  'Marketing Consultant',
  'Marketing Manager',
  'Massage Therapist',
  'Mechanic',
  'Mechanical Technician',
  'Medical Assistant',
  'Medical Laboratory Technician',
  'Medical Records Technician',
  'Mental Health Advocate',
  'Mental Health Counselor',
  'Meteorologist',
  'Microbiologist',
  'Mining Engineer',
  'Mobile App Developer',
  'Mobile Developer',
  'Motion Graphics Designer',
  'Mortgage Broker',
  'Music Producer',
  'Nail Technician',
  'Nanny',
  'Network Administrator',
  'Nurse',
  'Nurse Practitioner',
  'Nutritionist',
  'Occupational Health & Safety Specialist',
  'Occupational Therapist',
  'Office Manager',
  'Operations Director',
  'Optometrist',
  'Paralegal',
  'Park Ranger',
  'Patent Agent',
  'Patent Examiner',
  'Personal Assistant',
  'Personal Shopper',
  'Pharmacist',
  'Philanthropist',
  'Phlebotomist',
  'Photojournalist',
  'Photographer',
  'Physical Therapist',
  'Physician',
  'Physicist',
  'Pilot',
  'Plumber',
  'Police Officer',
  'Political Campaign Manager',
  'Political Scientist',
  'Postman',
  'Private Investigator',
  'Process Improvement Specialist',
  'Professor',
  'Programmer',
  'Program Manager',
  'Project Manager',
  'Property Manager',
  'Psychiatrist',
  'Psychologist',
  'Public Relations Specialist',
  'Quality Assurance Analyst',
  'Quality Control Manager',
  'Radio Host',
  'Real Estate Agent',
  'Real Estate Appraiser',
  'Rehabilitation Counselor',
  'Research Coordinator',
  'Research Scientist',
  'Restaurant Manager',
  'Retail Buyer',
  'Retail Manager',
  'Retail Stocker',
  'Robotics Engineer',
  'Safety Engineer',
  'Sales Coordinator',
  'Sales Engineer',
  'Sales Executive',
  'Sales Manager',
  'School Principal',
  'Screenwriter',
  'Science Communicator',
  'Security Guard',
  'Server',
  'Ship Captain',
  'Social Media Manager',
  'Social Worker',
  'Software Architect',
  'Software Developer',
  'Software Engineer',
  'Software Tester',
  'Sound Engineer',
  'Special Education Teacher',
  'Speech Pathologist',
  'Speech-Language Pathologist',
  'Sports Manager',
  'Statistical Analyst',
  'Statistician',
  'Stockbroker',
  'Surgeon',
  'Surveyor',
  'Sustainability Consultant',
  'Systems Analyst',
  'Talent Agent',
  'Tax Advisor',
  'Teacher',
  'Technical Support Specialist',
  'Technical Trainer',
  'Technician',
  'Tech Startup Founder',
  'Telecommunication Engineer',
  'Telemarketer',
  'Television Producer',
  'Therapist',
  'Tour Guide',
  'Traffic Engineer',
  'Transit Planner',
  'Translator',
  'Transportation Planner',
  'Travel Agent',
  'Travel Consultant',
  'Truck Driver',
  'Urban Planner',
  'UX/UI Designer',
  'Veterinarian',
  'Video Game Designer',
  'Virtual Event Coordinator',
  'Voiceover Artist',
  'Waiter/Waitress',
  'Water Treatment Specialist',
  'Web Content Manager',
  'Web Designer',
  'Web Developer',
  'Web Security Consultant',
  'Webmaster',
  'Wedding Planner',
  'Wellness Coordinator',
  'Welder',
  'Wildlife Biologist',
  'Writer',
  'Youth Worker',
  'Zookeeper',
  'Zoologist',
];
