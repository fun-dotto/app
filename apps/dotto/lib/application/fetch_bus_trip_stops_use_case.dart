import 'package:dotto/application/service/bus_schedule_source.dart';
import 'package:dotto/domain/entity/bus_schedule_trip_stop.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'fetch_bus_trip_stops_use_case.g.dart';

final class FetchBusTripStopsUseCase {
  const new(this._source);
  final BusScheduleSource _source;

  /// 便が存在しない場合は null を返す。[useApi] が true の場合は app-api から取得する。
  Future<List<BusScheduleTripStop>?> call(
    String tripId, {
    required bool useApi,
  }) => _source.of(useApi: useApi).fetchTripStops(tripId);
}

@riverpod
FetchBusTripStopsUseCase fetchBusTripStopsUseCase(Ref ref) =>
    FetchBusTripStopsUseCase(ref.watch(busScheduleSourceProvider));
