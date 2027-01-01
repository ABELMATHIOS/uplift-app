import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/tutor_application/domain/application_validator.dart';
import 'package:mobile/features/tutor_application/domain/enums.dart';

void main() {
  group('fullName', () {
    test('rejects empty and spaces', () {
      expect(TutorApplicationValidator.fullName(null), isNotNull);
      expect(TutorApplicationValidator.fullName('   '), isNotNull);
    });
    test('rejects very short names', () {
      expect(TutorApplicationValidator.fullName('Ab'), isNotNull);
    });
    test('accepts a normal name', () {
      expect(TutorApplicationValidator.fullName('Liul Tesfaye'), isNull);
    });
  });

  group('hourlyRate', () {
    test('rejects empty, text, zero and negative', () {
      expect(TutorApplicationValidator.hourlyRate(''), isNotNull);
      expect(TutorApplicationValidator.hourlyRate('abc'), isNotNull);
      expect(TutorApplicationValidator.hourlyRate('0'), isNotNull);
      expect(TutorApplicationValidator.hourlyRate('-50'), isNotNull);
    });
    test('accepts whole and decimal prices', () {
      expect(TutorApplicationValidator.hourlyRate('500'), isNull);
      expect(TutorApplicationValidator.hourlyRate('450.50'), isNull);
    });
  });

  group('yearsOfExperience', () {
    test('rejects empty, text, negative and too large', () {
      expect(TutorApplicationValidator.yearsOfExperience(''), isNotNull);
      expect(TutorApplicationValidator.yearsOfExperience('two'), isNotNull);
      expect(TutorApplicationValidator.yearsOfExperience('-1'), isNotNull);
      expect(TutorApplicationValidator.yearsOfExperience('61'), isNotNull);
    });
    test('accepts zero and normal values', () {
      expect(TutorApplicationValidator.yearsOfExperience('0'), isNull);
      expect(TutorApplicationValidator.yearsOfExperience('7'), isNull);
    });
  });

  group('teaching method and location', () {
    test('a method must be chosen', () {
      expect(TutorApplicationValidator.teachingMethod(null), isNotNull);
      expect(
          TutorApplicationValidator.teachingMethod(TeachingMethod.online),
          isNull);
    });
    test('online does not need a location', () {
      expect(
          TutorApplicationValidator.location('', TeachingMethod.online), isNull);
    });
    test('in person and both need a location', () {
      expect(TutorApplicationValidator.location('', TeachingMethod.inPerson),
          isNotNull);
      expect(TutorApplicationValidator.location('  ', TeachingMethod.both),
          isNotNull);
      expect(
          TutorApplicationValidator.location('Bole, Addis Ababa', TeachingMethod.inPerson),
          isNull);
    });
    test('enum values match the database', () {
      expect(TeachingMethod.inPerson.dbValue, 'in_person');
      expect(DocumentType.degreeCertificate.dbValue, 'degree_certificate');
    });
  });

  group('levels', () {
    test('at least one level is required', () {
      expect(TutorApplicationValidator.levels(<String>{}), isNotNull);
      expect(TutorApplicationValidator.levels({'level-1'}), isNull);
    });
  });

  group('document', () {
    const type = DocumentType.idDocument;

    test('a missing file is an error', () {
      expect(TutorApplicationValidator.document(null, type), isNotNull);
    });
    test('accepts pdf, jpg and jpeg in any letter case', () {
      for (final name in ['id.pdf', 'id.jpg', 'ID.JPEG', 'scan.PDF']) {
        final file = UploadedFileInfo(fileName: name, sizeBytes: 1000);
        expect(TutorApplicationValidator.document(file, type), isNull,
            reason: name);
      }
    });
    test('rejects other types and files without an extension', () {
      for (final name in ['id.png', 'id.docx', 'id']) {
        final file = UploadedFileInfo(fileName: name, sizeBytes: 1000);
        expect(TutorApplicationValidator.document(file, type), isNotNull,
            reason: name);
      }
    });
    test('5 MB is allowed, one byte more is not', () {
      const limit = TutorApplicationValidator.maxFileBytes;
      expect(
          TutorApplicationValidator.document(
              const UploadedFileInfo(fileName: 'a.pdf', sizeBytes: limit), type),
          isNull);
      expect(
          TutorApplicationValidator.document(
              const UploadedFileInfo(fileName: 'a.pdf', sizeBytes: limit + 1),
              type),
          isNotNull);
    });
  });
}
