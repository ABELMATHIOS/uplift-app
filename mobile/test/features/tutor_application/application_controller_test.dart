import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/tutor_application/application/application_controller.dart';
import 'package:mobile/features/tutor_application/domain/application_repository.dart';
import 'package:mobile/features/tutor_application/domain/application_validator.dart';
import 'package:mobile/features/tutor_application/domain/enums.dart';
import 'package:mobile/features/tutor_application/domain/models.dart';

/// A stand-in for the real repository. It writes down what was called, in order.
class FakeRepository implements TutorApplicationRepository {
  final List<String> calls = <String>[];
  Object? failOnSubmit;
  Completer<void>? holdSave;

  @override
  Future<List<CatalogSubject>> loadCatalog() async => const <CatalogSubject>[];

  @override
  Future<void> saveDraft(ApplicationForm form) async {
    calls.add('saveDraft');
    await holdSave?.future;
  }

  @override
  Future<void> uploadDocument(DocumentType type, PickedDocument document) async {
    calls.add('upload:${type.dbValue}');
  }

  @override
  Future<void> submit() async {
    calls.add('submit');
    final failure = failOnSubmit;
    if (failure != null) throw failure;
  }
}

PickedDocument pdf(String name) => PickedDocument(
      info: UploadedFileInfo(fileName: name, sizeBytes: 1000),
      bytes: Uint8List(0),
    );

/// A controller with a completely valid form.
ApplicationController filled(
  FakeRepository repo, {
  TeachingMethod method = TeachingMethod.online,
}) {
  final controller = ApplicationController(repo)
    ..setFullName('Liul Tesfaye')
    ..setHourlyRate('300')
    ..setYearsOfExperience('4')
    ..setTeachingMethod(method)
    ..toggleLevel('level-1');
  for (final type in DocumentType.values) {
    controller.setDocument(type, pdf('${type.dbValue}.pdf'));
  }
  return controller;
}

void main() {
  group('application status', () {
    test('reads every database value', () {
      expect(ApplicationStatus.fromDb('draft'), ApplicationStatus.draft);
      expect(ApplicationStatus.fromDb('submitted'), ApplicationStatus.submitted);
      expect(ApplicationStatus.fromDb('approved'), ApplicationStatus.approved);
      expect(ApplicationStatus.fromDb('rejected'), ApplicationStatus.rejected);
    });
    test('an unknown value is an error, not a guess', () {
      expect(() => ApplicationStatus.fromDb('pending'), throwsArgumentError);
    });
    test('each status leads to the right screen', () {
      expect(ApplicationStatus.draft.screen, ApplicationScreen.form);
      expect(ApplicationStatus.submitted.screen, ApplicationScreen.pending);
      expect(ApplicationStatus.rejected.screen, ApplicationScreen.rejected);
      expect(ApplicationStatus.approved.screen, ApplicationScreen.home);
    });
  });

  group('showing errors', () {
    test('an empty form shows no errors until the first submit', () {
      final controller = ApplicationController(FakeRepository());
      expect(controller.visibleErrors, isEmpty);
    });
    test('a first submit of an empty form shows every problem', () async {
      final repo = FakeRepository();
      final controller = ApplicationController(repo);
      expect(await controller.submit(), isFalse);
      expect(controller.visibleErrors.keys, containsAll(<String>[
        'fullName',
        'hourlyRate',
        'yearsOfExperience',
        'teachingMethod',
        'levels',
        'document_degree_certificate',
        'document_teaching_certificate',
        'document_id_document',
      ]));
      expect(repo.calls, isEmpty);
    });
    test('in person needs a location, online does not', () {
      final repo = FakeRepository();
      final inPerson = filled(repo, method: TeachingMethod.inPerson);
      expect(inPerson.validate().keys, contains('location'));
      inPerson.setLocation('Bole, Addis Ababa');
      expect(inPerson.validate(), isEmpty);
      expect(filled(repo).validate(), isEmpty);
    });
    test('a PNG is refused as a document', () {
      final controller = filled(FakeRepository())
        ..setDocument(DocumentType.idDocument, pdf('id.png'));
      expect(controller.validate().keys, contains('document_id_document'));
    });
    test('ticking a level twice unticks it', () {
      final controller = ApplicationController(FakeRepository())
        ..toggleLevel('level-1')
        ..toggleLevel('level-1');
      expect(controller.form.selectedLevelIds, isEmpty);
    });
  });

  group('submitting', () {
    test('saves, uploads the three documents, then submits, in that order',
        () async {
      final repo = FakeRepository();
      final controller = filled(repo);
      expect(await controller.submit(), isTrue);
      expect(repo.calls, <String>[
        'saveDraft',
        'upload:degree_certificate',
        'upload:teaching_certificate',
        'upload:id_document',
        'submit',
      ]);
      expect(controller.submitting, isFalse);
      expect(controller.submitError, isNull);
    });

    test('a database error becomes a friendly message', () async {
      final repo = FakeRepository()
        ..failOnSubmit = const ApplicationException('documents_required');
      final controller = filled(repo);
      expect(await controller.submit(), isFalse);
      expect(controller.submitError, 'Upload all three documents.');
      expect(controller.submitting, isFalse);
    });

    test('an unexpected error becomes the general message', () async {
      final repo = FakeRepository()..failOnSubmit = StateError('boom');
      final controller = filled(repo);
      expect(await controller.submit(), isFalse);
      expect(controller.submitError, messageForApplicationError('unknown'));
    });

    test('trying again after an error works and clears the message', () async {
      final repo = FakeRepository()
        ..failOnSubmit = const ApplicationException('profile_incomplete');
      final controller = filled(repo);
      expect(await controller.submit(), isFalse);
      expect(controller.submitError, isNotNull);

      repo.failOnSubmit = null;
      expect(await controller.submit(), isTrue);
      expect(controller.submitError, isNull);
    });

    test('a second tap while submitting is ignored', () async {
      final repo = FakeRepository()..holdSave = Completer<void>();
      final controller = filled(repo);

      final first = controller.submit();
      final second = await controller.submit();
      expect(second, isFalse);

      repo.holdSave!.complete();
      expect(await first, isTrue);
      expect(repo.calls.where((call) => call == 'submit').length, 1);
    });
  });
}
