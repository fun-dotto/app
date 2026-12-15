import 'package:dotto/application/fetch_bus_stops_use_case.dart';
import 'package:dotto/domain/entity/bus_schedule_stop.dart';
import 'package:dotto/domain/entity/flags.dart';
import 'package:dotto/presentation/common/feature_flag.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'bus_stops_state.g.dart';

@riverpod
final class BusStopsState extends _$BusStopsState {
  @override
  Future<List<BusScheduleStop>> build() => ref.watch(
    fetchBusStopsUseCaseProvider,
  )(useApi: ref.watch(featureFlagProvider(Flags.busApi)));
}
