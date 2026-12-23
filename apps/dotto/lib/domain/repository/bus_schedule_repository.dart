import 'package:dotto/domain/entity/bus_schedule_stop.dart';
import 'package:dotto/domain/entity/bus_schedule_trip_stop.dart';
import 'package:dotto/domain/entity/bus_service_day.dart';
import 'package:dotto/domain/entity/bus_trip_summary.dart';

abstract interface class BusScheduleRepository {
  Future<List<BusScheduleStop>> fetchStops();

  /// [stopId] と大学の間を走る便を、乗車時刻順に返す。
  Future<List<BusTripSummary>> fetchTrips({
    required String stopId,
    required bool isTo,
    required BusServiceDay day,
  });

  /// [BusTripSummary.id] の便の停車バス停を返す。便が存在しない場合は null。
  Future<List<BusScheduleTripStop>?> fetchTripStops(String tripId);

  /// 保存された選択バス停の ID を返す。未選択の場合は null。
  Future<String?> fetchSelectedStopId();
  Future<void> saveSelectedStop(BusScheduleStop stop);

  /// 初期表示する方向が大学行きかを返す。
  ///
  /// 大学付近なら大学発、それ以外は大学行きとする。位置情報を取得できない場合は、
  /// 最後に選択した方向 (未選択なら大学行き) とする。
  Future<bool> fetchInitialDirection();

  /// ユーザーが選択した方向を、位置情報を取得できない場合の初期値として保存する。
  Future<void> saveDirection({required bool isTo});
  Future<bool> fetchInitialWeekday();
}
