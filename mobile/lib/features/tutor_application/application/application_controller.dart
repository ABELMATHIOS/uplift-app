import 'package:flutter/foundation.dart';

import '../domain/application_repository.dart';
import '../domain/application_validator.dart';
import '../domain/enums.dart';
import '../domain/models.dart';

/// Holds what the tutor has entered, checks it, and runs the submit steps.
/// The screens listen to it and call its methods. It has no screen code.
class ApplicationController extends ChangeNotifier {
  ApplicationController(this._repository);

  final TutorApplicationRepository _repository;

  String _fullName = '';
  String _hourlyRate = '';
  String _yearsOfExperience = '';
  TeachingMethod? _teachingMethod;
  String _location = '';
  final Set<String> _selectedLevelIds = <String>{};
  final Map<DocumentType, PickedDocument> _documents =
      <DocumentType, PickedDocument>{};

  bool _showErrors = false;
  bool _submitting = false;
  String? _submitError;

  bool get submitting => _submitting;

  /// A message to show when submitting failed, or null.
  String? get submitError => _submitError;

  /// A snapshot of the current form.
  ApplicationForm get form => ApplicationForm(
        fullName: _fullName,
        hourlyRate: _hourlyRate,
        yearsOfExperience: _yearsOfExperience,
        teachingMethod: _teachingMethod,
        location: _location,
        selectedLevelIds: Set<String>.of(_selectedLevelIds),
        documents: Map<DocumentType, PickedDocument>.of(_documents),
      );

  void setFullName(String value) {
    _fullName = value;
    notifyListeners();
  }

  void setHourlyRate(String value) {
    _hourlyRate = value;
    notifyListeners();
  }

  void setYearsOfExperience(String value) {
    _yearsOfExperience = value;
    notifyListeners();
  }

  void setTeachingMethod(TeachingMethod? value) {
    _teachingMethod = value;
    notifyListeners();
  }

  void setLocation(String value) {
    _location = value;
    notifyListeners();
  }

  /// Ticks the level if it was not ticked, unticks it if it was.
  void toggleLevel(String levelId) {
    if (!_selectedLevelIds.remove(levelId)) {
      _selectedLevelIds.add(levelId);
    }
    notifyListeners();
  }

  /// Sets the picked file for a document, or removes it when [document] is null.
  void setDocument(DocumentType type, PickedDocument? document) {
    if (document == null) {
      _documents.remove(type);
    } else {
      _documents[type] = document;
    }
    notifyListeners();
  }

  /// Every problem with the form right now. The key says which field.
  Map<String, String> validate() {
    final errors = <String, String>{};

    void check(String key, String? message) {
      if (message != null) errors[key] = message;
    }

    check('fullName', TutorApplicationValidator.fullName(_fullName));
    check('hourlyRate', TutorApplicationValidator.hourlyRate(_hourlyRate));
    check('yearsOfExperience',
        TutorApplicationValidator.yearsOfExperience(_yearsOfExperience));
    check('teachingMethod',
        TutorApplicationValidator.teachingMethod(_teachingMethod));
    check('location',
        TutorApplicationValidator.location(_location, _teachingMethod));
    check('levels', TutorApplicationValidator.levels(_selectedLevelIds));
    for (final type in DocumentType.values) {
      check('document_${type.dbValue}',
          TutorApplicationValidator.document(_documents[type]?.info, type));
    }
    return errors;
  }

  /// The problems to show on screen. Nothing is shown until the tutor has
  /// tried to submit once, so an empty form does not start out covered in red.
  Map<String, String> get visibleErrors =>
      _showErrors ? validate() : const <String, String>{};

  /// Checks the form, saves it, uploads the documents and submits.
  /// Returns true when everything worked.
  Future<bool> submit() async {
    if (_submitting) return false;

    _showErrors = true;
    if (validate().isNotEmpty) {
      notifyListeners();
      return false;
    }

    _submitting = true;
    _submitError = null;
    notifyListeners();

    try {
      await _repository.saveDraft(form);
      for (final entry in _documents.entries) {
        await _repository.uploadDocument(entry.key, entry.value);
      }
      await _repository.submit();
      return true;
    } on ApplicationException catch (e) {
      _submitError = messageForApplicationError(e.code);
      return false;
    } catch (_) {
      _submitError = messageForApplicationError('unknown');
      return false;
    } finally {
      _submitting = false;
      notifyListeners();
    }
  }
}
