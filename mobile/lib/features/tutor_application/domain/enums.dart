/// How a tutor teaches. The [dbValue] must match the Postgres enum
/// `teaching_method` exactly: online, in_person, both.
enum TeachingMethod {
  online('online', 'Online'),
  inPerson('in_person', 'In person'),
  both('both', 'Both');

  const TeachingMethod(this.dbValue, this.label);

  /// The text saved in the database.
  final String dbValue;

  /// The text shown to the user.
  final String label;

  /// In-person and "both" lessons need a location.
  bool get needsLocation => this != TeachingMethod.online;
}

/// The three documents a tutor uploads. [dbValue] matches the Postgres enum
/// `document_type`.
enum DocumentType {
  degreeCertificate('degree_certificate', 'degree certificate'),
  teachingCertificate('teaching_certificate', 'teaching certificate'),
  idDocument('id_document', 'ID document');

  const DocumentType(this.dbValue, this.label);

  final String dbValue;
  final String label;
}
/// The state of a tutor's application. [dbValue] matches the Postgres enum
/// `application_status`: draft, submitted, approved, rejected.
enum ApplicationStatus {
  draft('draft'),
  submitted('submitted'),
  approved('approved'),
  rejected('rejected');

  const ApplicationStatus(this.dbValue);

  final String dbValue;

  /// Turns the text from the database into a status. An unknown word is a
  /// bug, so it throws instead of guessing.
  static ApplicationStatus fromDb(String value) {
    for (final status in values) {
      if (status.dbValue == value) return status;
    }
    throw ArgumentError('Unknown application status: $value');
  }

  /// Which screen a tutor with this status should see.
  ApplicationScreen get screen {
    switch (this) {
      case ApplicationStatus.draft:
        return ApplicationScreen.form;
      case ApplicationStatus.submitted:
        return ApplicationScreen.pending;
      case ApplicationStatus.rejected:
        return ApplicationScreen.rejected;
      case ApplicationStatus.approved:
        return ApplicationScreen.home;
    }
  }
}

/// The screens of the tutor application flow.
enum ApplicationScreen { form, pending, rejected, home }
