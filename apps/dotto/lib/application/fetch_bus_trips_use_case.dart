import 'package:dotto/application/service/bus_schedule_source.dart';
import 'package:dotto/domain/entity/bus_service_day.dart';
import 'package:dotto/domain/entity/bus_trip_summary.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'fetch_bus_trips_use_case.g.dart';

final class FetchBusTripsUseCase {
  const new(this._source);
  final BusScheduleSource _source;

  /// [useApi] が true の場合は app-api から取得する。
  Future<List<BusTripSummary>> call({
    required String stopId,
    required bool isTo,
    required BusServiceDay day,
    required bool useApi,
  }) => _source
      .of(useApi: useApi)
      .fetchTrips(stopId: stopId, isTo: isTo, day: day);
}

@riverpod
FetchBusTripsUseCase fetchBusTripsUseCase(Ref ref) =>
    FetchBusTripsUseCase(ref.watch(busScheduleSourceProvider));
