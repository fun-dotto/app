import 'package:dotto/data/bus_schedule_repository_impl.dart';
import 'package:dotto/domain/repository/bus_schedule_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'save_bus_direction_use_case.g.dart';

final class SaveBusDirectionUseCase {
  const new(this._repository);
  final BusScheduleRepository _repository;
  Future<void> call({required bool isTo}) =>
      _repository.saveDirection(isTo: isTo);
}

@riverpod
SaveBusDirectionUseCase saveBusDirectionUseCase(Ref ref) =>
    SaveBusDirectionUseCase(ref.watch(busScheduleRepositoryProvider));
