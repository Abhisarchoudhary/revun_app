class ResumeWorkExperience {
  final String title;
  final String company;
  final String startDate;
  final String endDate;
  final String description;

  ResumeWorkExperience({
    this.title = '',
    this.company = '',
    this.startDate = '',
    this.endDate = '',
    this.description = '',
  });

  factory ResumeWorkExperience.fromJson(Map<String, dynamic> json) {
    return ResumeWorkExperience(
      title: (json['title'] ?? '').toString(),
      company: (json['company'] ?? '').toString(),
      startDate: (json['start_date'] ?? '').toString(),
      endDate: (json['end_date'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
    );
  }
}

class ResumeEducationEntry {
  final String degree;
  final String school;
  final String field;
  final String grade;
  final String startDate;
  final String endDate;

  ResumeEducationEntry({
    this.degree = '',
    this.school = '',
    this.field = '',
    this.grade = '',
    this.startDate = '',
    this.endDate = '',
  });

  factory ResumeEducationEntry.fromJson(Map<String, dynamic> json) {
    return ResumeEducationEntry(
      degree: (json['degree'] ?? '').toString(),
      school: (json['school'] ?? '').toString(),
      field: (json['field'] ?? '').toString(),
      grade: (json['grade'] ?? '').toString(),
      startDate: (json['start_date'] ?? '').toString(),
      endDate: (json['end_date'] ?? '').toString(),
    );
  }
}

class ResumeParsedData {
  final String email;
  final String phone;
  final String countryCode;
  final String firstName;
  final String lastName;
  final String currentLocation;
  final List<String> skills;
  final List<String> languages;
  final List<String> certifications;
  final List<ResumeWorkExperience> workExperience;
  final List<ResumeEducationEntry> education;

  ResumeParsedData({
    this.email = '',
    this.phone = '',
    this.countryCode = '',
    this.firstName = '',
    this.lastName = '',
    this.currentLocation = '',
    this.skills = const [],
    this.languages = const [],
    this.certifications = const [],
    this.workExperience = const [],
    this.education = const [],
  });

  factory ResumeParsedData.fromJson(Map<String, dynamic> json) {
    List<String> asStringList(dynamic raw) {
      if (raw is List) {
        return raw.map((e) => e?.toString() ?? '').where((e) => e.isNotEmpty).toList();
      }
      return const [];
    }

    return ResumeParsedData(
      email: (json['email'] ?? '').toString(),
      phone: (json['phone'] ?? '').toString(),
      countryCode: (json['country_code'] ?? '').toString(),
      firstName: (json['first_name'] ?? '').toString(),
      lastName: (json['last_name'] ?? '').toString(),
      currentLocation: (json['current_location'] ?? '').toString(),
      skills: asStringList(json['skills']),
      languages: asStringList(json['languages']),
      certifications: asStringList(json['certifications']),
      workExperience: (json['work_experience'] is List)
          ? (json['work_experience'] as List)
              .whereType<Map<String, dynamic>>()
              .map(ResumeWorkExperience.fromJson)
              .toList()
          : const [],
      education: (json['education'] is List)
          ? (json['education'] as List)
              .whereType<Map<String, dynamic>>()
              .map(ResumeEducationEntry.fromJson)
              .toList()
          : const [],
    );
  }
}

/// In-memory holder so every resume-signup page can read auto-fill values
/// without threading them through every Navigator argument.
class ResumeParsedDataStore {
  ResumeParsedDataStore._();

  static String? resumeId;
  static ResumeParsedData? data;

  static void clear() {
    resumeId = null;
    data = null;
  }
}
