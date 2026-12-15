import 'package:dotto/application/fetch_bus_initial_direction_use_case.dart';
import 'package:dotto/application/save_bus_direction_use_case.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
part 'bus_initial_direction_state.g.dart';

@riverpod
final class BusInitialDirectionState extends _$BusInitialDirectionState {
  @override
  Future<bool> build() => ref.watch(fetchBusInitialDirectionUseCaseProvider)();

  /// ユーザーが選択した方向を、次回以降の初期値として保存する。
  ///
  /// 表示中の方向は画面側で管理しているため、状態は更新しない。
  Future<void> saveDirection({required bool isTo}) =>
      ref.read(saveBusDirectionUseCaseProvider)(isTo: isTo);
}
