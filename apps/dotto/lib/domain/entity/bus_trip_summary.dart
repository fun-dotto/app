import 'package:freezed_annotation/freezed_annotation.dart';

part 'bus_trip_summary.freezed.dart';

/// 選択バス停と大学の間の 1 便分の乗降情報。
@freezed
abstract class BusTripSummary with _$BusTripSummary {
  const factory({
    /// 便の時刻表を取得するための ID。
    required String id,
    required String route,

    /// 乗車時刻 (当日 0 時からの経過時間)。
    required Duration departureTime,

    /// 降車時刻 (当日 0 時からの経過時間)。
    required Duration arrivalTime,

    /// 選択バス停を経由せず、亀田支所前で乗降する便か。
    required bool isFallback,
  }) = _BusTripSummary;
  const new _();

  /// 運行終了を表す路線。時刻表を持たない。
  static const serviceEndedRoute = '0';

  bool get isServiceEnded => route == serviceEndedRoute;
}
