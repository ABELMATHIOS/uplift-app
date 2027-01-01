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
