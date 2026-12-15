import 'package:dotto/application/fetch_bus_trip_stops_use_case.dart';
import 'package:dotto/domain/entity/bus_schedule_trip_stop.dart';
import 'package:dotto/domain/entity/flags.dart';
import 'package:dotto/presentation/common/feature_flag.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'bus_trip_stops_state.g.dart';

/// 便の停車バス停。便が存在しない場合は null。
@riverpod
final class BusTripStopsState extends _$BusTripStopsState {
  @override
  Future<List<BusScheduleTripStop>?> build(String tripId) => ref.watch(
    fetchBusTripStopsUseCaseProvider,
  )(tripId, useApi: ref.watch(featureFlagProvider(Flags.busApi)));
}
