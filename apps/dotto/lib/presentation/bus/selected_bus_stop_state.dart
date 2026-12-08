import 'package:dotto/application/fetch_selected_bus_stop_use_case.dart';
import 'package:dotto/application/save_selected_bus_stop_use_case.dart';
import 'package:dotto/domain/entity/bus_schedule_stop.dart';
import 'package:dotto/domain/entity/domain_error.dart';
import 'package:dotto/presentation/bus/bus_stops_state.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'selected_bus_stop_state.g.dart';

// バス停一覧の取得失敗を引き継ぐため、自動リトライせずエラーを表示する。
Duration? _noRetry(int retryCount, Object error) => null;

@Riverpod(retry: _noRetry)
final class SelectedBusStopState extends _$SelectedBusStopState {
  @override
  Future<BusScheduleStop> build() async {
    final stops = await ref.watch(busStopsStateProvider.future);
    return await ref.watch(fetchSelectedBusStopUseCaseProvider)(stops);
  }

  Future<bool> selectBusStop(BusScheduleStop stop) async {
    try {
      await ref.read(saveSelectedBusStopUseCaseProvider)(stop);
      state = AsyncData(stop);
      return true;
    } on DomainError catch (error, stackTrace) {
      state = AsyncError<BusScheduleStop>(error, stackTrace);
      return false;
    }
  }
}
