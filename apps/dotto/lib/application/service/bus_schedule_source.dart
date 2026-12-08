import 'package:dotto/data/bus_schedule_api_repository_impl.dart';
import 'package:dotto/data/bus_schedule_repository_impl.dart';
import 'package:dotto/domain/repository/bus_schedule_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'bus_schedule_source.g.dart';

/// フラグに応じて、バスの情報の取得元 (app-api / Realtime Database) を選ぶ。
final class BusScheduleSource {
  const new(this._repository, this._apiRepository);
  final BusScheduleRepository _repository;
  final BusScheduleRepository _apiRepository;

  BusScheduleRepository of({required bool useApi}) =>
      useApi ? _apiRepository : _repository;
}

@riverpod
BusScheduleSource busScheduleSource(Ref ref) => BusScheduleSource(
  ref.watch(busScheduleRepositoryProvider),
  ref.watch(busScheduleApiRepositoryProvider),
);
