import 'package:dotto/application/fetch_bus_trips_use_case.dart';
import 'package:dotto/domain/entity/bus_service_day.dart';
import 'package:dotto/domain/entity/bus_trip_summary.dart';
import 'package:dotto/domain/entity/flags.dart';
import 'package:dotto/presentation/common/feature_flag.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'bus_trips_state.g.dart';

@riverpod
final class BusTripsState extends _$BusTripsState {
  @override
  Future<List<BusTripSummary>> build({
    required String stopId,
    required bool isTo,
    required BusServiceDay day,
  }) => ref.watch(fetchBusTripsUseCaseProvider)(
    stopId: stopId,
    isTo: isTo,
    day: day,
    useApi: ref.watch(featureFlagProvider(Flags.busApi)),
  );
}
