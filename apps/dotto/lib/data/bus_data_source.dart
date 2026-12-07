import 'package:dotto/data/bus_data_source_impl.dart';
import 'package:dotto/data/holiday_data_source.dart';
import 'package:dotto/data/location_data_source.dart';
import 'package:dotto/data/preference_data_source.dart';
import 'package:dotto/data/realtime_database_data_source.dart';
import 'package:dotto/foundation/log/logger.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'bus_data_source.g.dart';

abstract interface class BusDataSource {
  Future<Object?> fetch(String path);
  Future<String?> readSelectedStopId();
  Future<void> saveSelectedStopId(String id);

  /// 位置情報を取得できない場合は null を返す。
  Future<bool?> isNearUniversity();
  Future<bool?> readLastDirectionIsTo();
  Future<void> saveLastDirectionIsTo({required bool isTo});
  Future<Set<String>> fetchHolidayDates();
  DateTime now();
}

@riverpod
BusDataSource busDataSource(Ref ref) => BusDataSourceImpl(
  ref.watch(loggerProvider),
  ref.watch(realtimeDatabaseDataSourceProvider),
  ref.watch(preferenceDataSourceProvider),
  ref.watch(locationDataSourceProvider),
  ref.watch(holidayDataSourceProvider),
);
