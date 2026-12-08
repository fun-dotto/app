import 'package:dotto/application/service/bus_schedule_source.dart';
import 'package:dotto/domain/entity/bus_schedule_stop.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'fetch_bus_stops_use_case.g.dart';

final class FetchBusStopsUseCase {
  const new(this._source);
  final BusScheduleSource _source;

  /// [useApi] が true の場合は app-api から取得する。
  Future<List<BusScheduleStop>> call({required bool useApi}) =>
      _source.of(useApi: useApi).fetchStops();
}

@riverpod
FetchBusStopsUseCase fetchBusStopsUseCase(Ref ref) =>
    FetchBusStopsUseCase(ref.watch(busScheduleSourceProvider));
