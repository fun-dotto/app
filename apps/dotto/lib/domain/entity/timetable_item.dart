import 'package:dotto/domain/entity/subject_requirement_type.dart';
import 'package:dotto/domain/entity/subject_summary.dart';
import 'package:dotto/domain/entity/timetable_slot.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'timetable_item.freezed.dart';

@freezed
abstract class TimetableItem with _$TimetableItem {
  const factory({
    required String id,
    required SubjectSummary subject,
    required TimetableSlot? slot,
    // 履修登録画面で使用
    bool? isAddedToTimetable,
    // 履修登録画面で使用。登録済みの科目の、ユーザーにとっての必修区分
    SubjectRequirementType? requirementType,
  }) = _TimetableItem;
}
