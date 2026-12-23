import 'package:dotto/data/bus_schedule_repository_impl.dart';
import 'package:dotto/domain/entity/bus_schedule_stop.dart';
import 'package:dotto/domain/repository/bus_schedule_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'fetch_selected_bus_stop_use_case.g.dart';

/// 保存された選択バス停を、取得済みのバス停一覧から解決する。
///
/// バス停一覧を再取得しないよう、呼び出し側が取得済みの一覧を渡す。
final class FetchSelectedBusStopUseCase {
  const new(this._repository);
  final BusScheduleRepository _repository;

  Future<BusScheduleStop> call(List<BusScheduleStop> stops) async =>
      BusScheduleStop.selectFrom(
        stops,
        await _repository.fetchSelectedStopId(),
      );
}

@riverpod
FetchSelectedBusStopUseCase fetchSelectedBusStopUseCase(Ref ref) =>
    FetchSelectedBusStopUseCase(ref.watch(busScheduleRepositoryProvider));
