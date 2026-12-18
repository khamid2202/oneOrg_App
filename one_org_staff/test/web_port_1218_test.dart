import 'package:flutter_test/flutter_test.dart';
import 'package:one_org_staff/features/lessons/application/grading_sheet_controller.dart';
import 'package:one_org_staff/features/lessons/application/lessons_outbox.dart';
import 'package:one_org_staff/features/lessons/domain/lessons_repository.dart';

import 'support/fake_lessons_repository.dart';

void main() {
  group('homework photos', () {
    late FakeLessonsRepository repository;

    Future<GradingSheetController> open({
      HomeworkStep homework = const HomeworkStep(),
    }) async {
      repository = FakeLessonsRepository(
        sheet: GradingSheet(
          lesson: LessonDetail(
            id: 7,
            date: DateTime.now(),
            startTime: '00:00:00',
            endTime: '23:59:00',
            homeworkStep: homework,
          ),
          students: const [],
        ),
      );
      final sheet = GradingSheetController(
        repository: repository,
        outbox: LessonsOutbox(upload: repository.upload),
        lessonId: 7,
      );
      await sheet.load();
      return sheet;
    }

    test(
      'a photo alone is custom homework; the last one off leaves none',
      () async {
        final sheet = await open();
        expect(
          await sheet.addHomeworkPhotos([
            [1, 2, 3],
          ]),
          0,
        );
        await pumpEventQueue();
        expect(repository.homeworkSaves.last, {
          'choice': 'custom',
          'text': '',
          'note': null,
          'attachments': [
            {
              'name': repository.photoUploads.single,
              'url': 'https://cdn.test/1.jpg',
            },
          ],
        });

        // The fake server's copy has no photo, so put one back first.
        sheet
          ..changeHomework(
            sheet.homework.copyWith(
              choice: HomeworkStep.choiceCustom,
              text: '',
              photos: const [
                HomeworkPhoto(name: 'p', url: 'https://cdn.test/1.jpg'),
              ],
            ),
          )
          ..removeHomeworkPhoto('https://cdn.test/1.jpg');
        expect(sheet.homework.choice, HomeworkStep.choiceNone);
        await pumpEventQueue();
        expect(repository.homeworkSaves.last['choice'], 'none');
        sheet.dispose();
      },
    );

    test('photos saved elsewhere stay unless changed here', () async {
      final sheet = await open(
        homework: const HomeworkStep(
          planItems: ['Ex. 1-4'],
          choice: HomeworkStep.choicePlan,
          text: 'Ex. 1-4',
          photos: [HomeworkPhoto(name: 'a', url: 'https://cdn.test/a.jpg')],
        ),
      );
      sheet.changeHomework(sheet.homework.copyWith(note: 'Bring rulers'));
      await pumpEventQueue();
      expect(repository.homeworkSaves.last.containsKey('attachments'), isFalse);

      sheet.removeHomeworkPhoto('https://cdn.test/a.jpg');
      expect(sheet.homework.choice, HomeworkStep.choicePlan);
      await pumpEventQueue();
      expect(repository.homeworkSaves.last['attachments'], isEmpty);
      sheet.dispose();
    });

    test('no more than ten photos go up', () async {
      final sheet = await open();
      final failed = await sheet.addHomeworkPhotos([
        for (var i = 0; i < 12; i++) [i],
      ]);
      expect(failed, 2);
      expect(sheet.homework.photos, hasLength(10));
      sheet.dispose();
    });
  });
}
