import 'package:dotto/data/clock.dart';
import 'package:dotto/data/domain_error_mapper.dart';
import 'package:dotto/data/holiday_data_source.dart';
import 'package:dotto/data/location_data_source.dart';
import 'package:dotto/data/preference_data_source.dart';
import 'package:dotto/data/realtime_database_data_source.dart';
import 'package:dotto/domain/entity/bus_schedule.dart';
import 'package:dotto/domain/entity/bus_schedule_stop.dart';
import 'package:dotto/domain/entity/bus_schedule_trip.dart';
import 'package:dotto/domain/entity/bus_schedule_trip_stop.dart';
import 'package:dotto/domain/entity/bus_service_day.dart';
import 'package:dotto/domain/entity/bus_trip_id.dart';
import 'package:dotto/domain/entity/bus_trip_summary.dart';
import 'package:dotto/domain/entity/domain_error.dart';
import 'package:dotto/domain/entity/user_preference_keys.dart';
import 'package:dotto/domain/repository/bus_schedule_repository.dart';
import 'package:dotto/foundation/log/logger.dart';
import 'package:dotto/helper/date_formatter.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'bus_schedule_repository_impl.g.dart';

@riverpod
BusScheduleRepository busScheduleRepository(Ref ref) =>
    BusScheduleRepositoryImpl(
      ref.watch(realtimeDatabaseDataSourceProvider),
      ref.watch(preferenceDataSourceProvider),
      ref.watch(locationDataSourceProvider),
      ref.watch(holidayDataSourceProvider),
      ref.watch(clockProvider),
      ref.watch(loggerProvider),
    );

/// Realtime Database の時刻表を全件取得し、端末内で絞り込む [BusScheduleRepository]。
///
/// 便 ID には時刻表内の位置を表す [BusTripId] を用いる。
final class BusScheduleRepositoryImpl implements BusScheduleRepository {
  const new(
    this._database,
    this._preferences,
    this._location,
    this._holidays,
    this._now,
    this._logger,
  );
  final RealtimeDatabaseDataSource _database;
  final PreferenceDataSource _preferences;
  final LocationDataSource _location;
  final HolidayDataSource _holidays;
  final DateTime Function() _now;
  final Logger _logger;
  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on DomainError {
      rethrow;
    } on Exception catch (e, st) {
      throw mapDomainError(e: e, stackTrace: st);
    }
    // Firebase の動的データに起因する型不一致を境界で変換する。
    // ignore: avoid_catching_errors
    on TypeError catch (e, st) {
      throw DomainError(
        type: DomainErrorType.invalidResponse,
        message: e.toString(),
        stackTrace: st,
      );
    }
  }

  @override
  Future<List<BusScheduleStop>> fetchStops() =>
      _guard(() async => (await _fetchSchedule()).allStops);

  @override
  Future<List<BusTripSummary>> fetchTrips({
    required String stopId,
    required bool isTo,
    required BusServiceDay day,
  }) => _guard(() async {
    final isWeekday = switch (day) {
      BusServiceDaySchedule(:final isWeekday) => isWeekday,
      BusServiceDate(:final date) => await _isWeekday(date),
    };
    final trips = (await _fetchSchedule()).tripsOf(
      isTo: isTo,
      isWeekday: isWeekday,
    );
    return [
      for (final (index, trip) in trips.indexed)
        if (trip.leg(selectedStopId: stopId, isTo: isTo) case final leg?)
          BusTripSummary(
            id: BusTripId(isTo: isTo, isWeekday: isWeekday, index: index).value,
            route: trip.route,
            departureTime: leg.from.time,
            arrivalTime: leg.to.time,
            isFallback: leg.isFallback,
          ),
    ];
  });

  @override
  Future<List<BusScheduleTripStop>?> fetchTripStops(String tripId) =>
      _guard(() async {
        final id = BusTripId.tryParse(tripId);
        if (id == null) return null;
        return (await _fetchSchedule()).tripOf(id)?.stops;
      });

  Future<BusSchedule> _fetchSchedule() async {
    final rawStops = await _database.fetch('bus/stops');
    final rawTrips = await _database.fetch('bus/trips');
    if (rawStops is! List || rawTrips is! Map) {
      throw const DomainError(
        type: DomainErrorType.invalidResponse,
        message: 'Invalid bus schedule',
      );
    }
    final stops = rawStops
        .map((e) => parseStop(Map<String, dynamic>.from(e as Map)))
        .toList();
    final trips = <String, Map<String, List<BusScheduleTrip>>>{};
    for (final entry in rawTrips.entries) {
      trips[entry.key as String] = {
        for (final day in (entry.value as Map).entries)
          day.key as String: (day.value as List)
              .map((e) => parseTrip(Map<String, dynamic>.from(e as Map), stops))
              .toList(),
      };
    }
    return BusSchedule(trips: trips, allStops: stops);
  }

  @override
  Future<String?> fetchSelectedStopId() => _guard(
    () async =>
        // 以前は int で保存していたため、旧形式の値も文字列として読み込む。
        switch (await _preferences.get(UserPreferenceKeys.myBusStop)) {
          final String id => id,
          final int id => id.toString(),
          _ => null,
        },
  );
  @override
  Future<void> saveSelectedStop(BusScheduleStop stop) => _guard(
    () => _preferences.setString(UserPreferenceKeys.myBusStop, stop.id),
  );
  @override
  Future<bool> fetchInitialDirection() => _guard(() async {
    return switch (await _location.isNearUniversity()) {
      final bool isNear => !isNear,
      null =>
        await _preferences.getBool(UserPreferenceKeys.busLastDirectionIsTo) ??
            true,
    };
  });
  @override
  Future<void> saveDirection({required bool isTo}) => _guard(
    () => _preferences.setBool(
      UserPreferenceKeys.busLastDirectionIsTo,
      value: isTo,
    ),
  );
  @override
  Future<bool> fetchInitialWeekday() => _guard(() => _isWeekday(_now()));

  /// [date] が平日ダイヤかを返す。祝日を取得できない場合は土日だけで判定する。
  Future<bool> _isWeekday(DateTime date) async {
    try {
      final holidays = await _holidays.getHolidayDates();
      return date.weekday <= DateTime.friday &&
          !holidays.contains(DateFormatter.date(date));
    } on DomainError catch (error, stackTrace) {
      await _logger.logError(error, stackTrace);
      return date.weekday <= DateTime.friday;
    }
  }

  static BusScheduleStop parseStop(Map<String, dynamic> map) {
    final rawId = map['id'];
    final id = switch (rawId) {
      final num v => v.toInt().toString(),
      final String v => v,
      _ => throw FormatException('Invalid BusScheduleStop id', rawId),
    };
    final rawRoute = map['route'];
    if (rawRoute is! List) {
      throw FormatException('BusScheduleStop route must be a list', rawRoute);
    }
    final routeList = rawRoute.map((e) => e.toString()).toList();
    return BusScheduleStop(
      id: id,
      name: map['name'] as String,
      routeList: routeList,
      reverse: map['reverse'] as bool?,
      selectable: map['selectable'] as bool?,
    );
  }

  static BusScheduleTrip parseTrip(
    Map<String, dynamic> map,
    List<BusScheduleStop> allStops,
  ) {
    final stopsList = map['stops'] as List;
    final busStopById = {for (final stop in allStops) stop.id: stop};
    return BusScheduleTrip(
      route: map['route'] as String,
      stops: stopsList.map((e) {
        final stopMap = Map<String, dynamic>.from(e as Map);
        final id = stopMap['id'].toString();
        final targetBusScheduleStop = busStopById[id];
        if (targetBusScheduleStop == null) {
          throw FormatException('Unknown bus stop id: $id');
        }
        return parseTripStop(targetBusScheduleStop, stopMap);
      }).toList(),
    );
  }

  static BusScheduleTripStop parseTripStop(
    BusScheduleStop stop,
    Map<String, dynamic> map,
  ) {
    final timeStr = map['time'] as String;
    final timeStrList = timeStr.split(':');
    if (timeStrList.length != 2) {
      throw FormatException('Invalid time format (expected HH:mm)', timeStr);
    }
    final hour = int.tryParse(timeStrList[0]);
    final minute = int.tryParse(timeStrList[1]);
    if (hour == null || minute == null) {
      throw FormatException('Invalid time format (expected HH:mm)', timeStr);
    }
    return BusScheduleTripStop(
      time: Duration(hours: hour, minutes: minute),
      stop: stop,
      terminal: map['terminal'] as int?,
    );
  }
}
