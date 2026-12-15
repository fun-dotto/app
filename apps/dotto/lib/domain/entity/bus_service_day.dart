import 'package:freezed_annotation/freezed_annotation.dart';

part 'bus_service_day.freezed.dart';

/// 時刻表を取得する対象日。
@freezed
sealed class BusServiceDay with _$BusServiceDay {
  /// 直近の平日または休日のダイヤ。
  const factory schedule({required bool isWeekday}) = BusServiceDaySchedule;

  /// 特定の日付のダイヤ。[date] の時刻は 0 時に揃える。
  const factory date(DateTime date) = BusServiceDate;
}
