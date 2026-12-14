import 'package:dotto/domain/entity/subject_requirement_type.dart';
import 'package:dotto/domain/entity/subject_summary.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'course_registration.freezed.dart';

@freezed
abstract class CourseRegistration with _$CourseRegistration {
  const factory({
    required String id,
    required SubjectSummary subject,
    // ログイン中のユーザーにとっての必修区分。サーバーが判定できない場合は null
    SubjectRequirementType? requirementType,
  }) = _CourseRegistration;
}
