import 'enums.dart';
import 'models.dart';

/// Thrown when the database refuses something. [code] is the error code the
/// database function raised, for example `documents_required`.
class ApplicationException implements Exception {
  const ApplicationException(this.code);

  final String code;

  @override
  String toString() => 'ApplicationException($code)';
}

/// Everything the tutor application needs from the outside world. The real
/// version (a later step) talks to Supabase. The tests use a fake one, so the
/// logic can be tested without a network.
abstract class TutorApplicationRepository {
  Future<List<CatalogSubject>> loadCatalog();

  Future<void> saveDraft(ApplicationForm form);

  Future<void> uploadDocument(DocumentType type, PickedDocument document);

  Future<void> submit();
}

/// A friendly message for a database error code.
String messageForApplicationError(String code) {
  switch (code) {
    case 'profile_incomplete':
      return 'Please complete all the fields.';
    case 'levels_required':
      return 'Choose at least one subject and level.';
    case 'documents_required':
      return 'Upload all three documents.';
    case 'already_submitted':
      return 'Your application was already submitted.';
    case 'already_approved':
      return 'Your application is already approved.';
    default:
      return 'Something went wrong. Please try again.';
  }
}
