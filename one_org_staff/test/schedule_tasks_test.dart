import 'package:flutter_test/flutter_test.dart';
import 'package:one_org_staff/features/lessons/domain/day_rows.dart';
import 'package:one_org_staff/features/lessons/domain/lessons_repository.dart';

TeacherLesson _lesson(int id, String start, String end) => TeacherLesson(
  id: id,
  subject: 'Algebra',
  classLabel: '7-A',
  startTime: start,
  endTime: end,
);

ScheduleTask _task(int id, String? time) =>
    ScheduleTask(id: id, title: 'Task $id', dueTime: time);

void main() {
  test('tasks sit between lessons at their deadline', () {
    final layout = layoutDay(
      const [],
      LessonDay(
        lessons: [_lesson(1, '08:00', '08:45'), _lesson(2, '10:30', '11:15')],
      ),
    );
    final placed = placeTasks(layout, [
      _task(1, '09:40'), // in a gap
      _task(2, '11:00'), // during a lesson: moves up to its start
      _task(3, null), // no time: under the day
      _task(4, '19:00'), // after the last bell: under the day
      _task(5, '07:00'), // before the first bell: at the top
    ]);
    final rows = {
      for (final row in placed.rows)
        for (final task in row.tasks) task.id: row.at,
    };
    expect(rows[1], 9 * 60 + 40);
    expect(rows[2], 10 * 60 + 30);
    expect(rows[5], 8 * 60);
    expect(placed.later.map((task) => task.id), [3, 4]);
  });

  test('a schedule task reads the API row', () {
    final task = ScheduleTask.fromJson({
      'id': 31,
      'title': 'Submit papers',
      'due_date': '2026-11-28',
      'due_time': '17:00:00',
      'priority': 'high',
      'status': 'open',
      'my_status': 'pending',
      'points': null,
      'department': 'Science',
    })!;
    expect(task.dueTime, '17:00');
    expect(task.high, isTrue);
    expect(task.waiting, isTrue);
    expect(task.withStatus('done').done, isTrue);
  });
}
