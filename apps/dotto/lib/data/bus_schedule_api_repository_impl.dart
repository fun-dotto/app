import 'package:dotto/data/app_api_mapper.dart';
import 'package:dotto/data/app_api_transport.dart';
import 'package:dotto/data/bus_schedule_repository_impl.dart';
import 'package:dotto/data/clock.dart';
import 'package:dotto/data/domain_error_mapper.dart';
import 'package:dotto/data/holiday_data_source.dart';
import 'package:dotto/domain/entity/bus_schedule_stop.dart';
import 'package:dotto/domain/entity/bus_schedule_trip_stop.dart';
import 'package:dotto/domain/entity/bus_service_day.dart';
import 'package:dotto/domain/entity/bus_trip_summary.dart';
import 'package:dotto/domain/entity/domain_error.dart';
import 'package:dotto/domain/repository/bus_schedule_repository.dart';
import 'package:dotto/foundation/log/logger.dart';
import 'package:dotto/helper/date_formatter.dart';
import 'package:dotto_app_api/app/v1/bus_stop.connect.client.dart';
import 'package:dotto_app_api/app/v1/bus_stop.pb.dart' as api;
import 'package:dotto_app_api/app/v1/bus_timetable_stop.connect.client.dart';
import 'package:dotto_app_api/app/v1/bus_timetable_stop.pb.dart' as api;
import 'package:dotto_app_api/app/v1/bus_trip.connect.client.dart';
import 'package:dotto_app_api/app/v1/bus_trip.pb.dart' as api;
import 'package:protobuf/well_known_types/google/protobuf/timestamp.pb.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'bus_schedule_api_repository_impl.g.dart';

/// app-api から画面ごとに必要な分だけバスの情報を取得する [BusScheduleRepository]。
///
/// 端末に保存する設定 (選択バス停 ID、初期方向、初期曜日) は従来の実装に委譲する。
@riverpod
BusScheduleRepository busScheduleApiRepository(Ref ref) =>
    BusScheduleApiRepositoryImpl(
      BusStopServiceClient(ref.watch(appApiTransportProvider)),
      BusTripServiceClient(ref.watch(appApiTransportProvider)),
      BusTimetableStopServiceClient(ref.watch(appApiTransportProvider)),
      ref.watch(holidayDataSourceProvider),
      ref.watch(clockProvider),
      ref.watch(busScheduleRepositoryProvider),
      ref.watch(loggerProvider),
    );

final class BusScheduleApiRepositoryImpl implements BusScheduleRepository {
  const new(
    this._stopClient,
    this._tripClient,
    this._timetableStopClient,
    this._holidays,
    this._now,
    this._fallback,
    this._logger,
  );

  final BusStopServiceClient _stopClient;
  final BusTripServiceClient _tripClient;
  final BusTimetableStopServiceClient _timetableStopClient;
  final HolidayDataSource _holidays;
  final DateTime Function() _now;
  final BusScheduleRepository _fallback;
  final Logger _logger;

  static const _searchDays = 14;

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on DomainError catch (e, st) {
      await _logger.logError(e, st, reason: 'BusScheduleApiRepositoryImpl');
      rethrow;
    } on Exception catch (e, st) {
      final error = mapDomainError(e: e, stackTrace: st);
      await _logger.logError(e, st, reason: 'BusScheduleApiRepositoryImpl');
      throw error;
    }
    // API レスポンスの想定外の形に起因する Error も原因調査のため記録する。
    // ignore: avoid_catching_errors
    on Error catch (e, st) {
      await _logger.logError(e, st, reason: 'BusScheduleApiRepositoryImpl');
      rethrow;
    }
  }

  @override
  Future<List<BusScheduleStop>> fetchStops() => _guard(() async {
    final response = await _stopClient.listBusStops(api.ListBusStopsRequest());
    return [
      for (final stop in response.busStops)
        BusScheduleStop(
          id: stop.id,
          name: stop.name,
          routeList: const [],
          selectable: stop.id != BusScheduleStop.universityId,
        ),
    ];
  });

  @override
  Future<List<BusTripSummary>> fetchTrips({
    required String stopId,
    required bool isTo,
    required BusServiceDay day,
  }) => _guard(() async {
    final date = switch (day) {
      BusServiceDaySchedule(:final isWeekday) => await _serviceDate(
        isWeekday: isWeekday,
      ),
      BusServiceDate(:final date) => date,
    };
    final response = await _tripClient.listBusTrips(
      api.ListBusTripsRequest(
        date: toApiDate(date),
        stopId: stopId,
        direction: isTo
            ? api.BusTripDirection.BUS_TRIP_DIRECTION_TO_UNIVERSITY
            : api.BusTripDirection.BUS_TRIP_DIRECTION_FROM_UNIVERSITY,
      ),
    );
    return [
      for (final trip in response.busTrips)
        BusTripSummary(
          id: trip.id,
          route: trip.route.name.isNotEmpty ? trip.route.name : trip.route.id,
          departureTime: _timeOfDay(trip.departureTime),
          arrivalTime: _timeOfDay(trip.arrivalTime),
          // stops は乗車・乗り換え・降車バス停の順で、大学でない側の端が実際の乗降バス停。
          isFallback: switch (isTo
              ? trip.stops.firstOrNull
              : trip.stops.lastOrNull) {
            final stop? => stop.id != stopId,
            null => false,
          },
        ),
    ]..sort((a, b) => a.departureTime.compareTo(b.departureTime));
  });

  @override
  Future<List<BusScheduleTripStop>?> fetchTripStops(String tripId) =>
      _guard(() async {
        final response = await _timetableStopClient.listBusTimetableStops(
          api.ListBusTimetableStopsRequest(tripId: tripId),
        );
        if (response.busTimetableStops.isEmpty) return null;
        return [
          for (final raw in response.busTimetableStops)
            BusScheduleTripStop(
              time: _timeOfDay(raw.departureTime),
              stop: BusScheduleStop(
                id: raw.stop.id,
                name: raw.stop.name,
                routeList: const [],
              ),
            ),
        ]..sort((a, b) => a.time.compareTo(b.time));
      });

  /// 今日以降で最も近い、平日または休日の日付を返す。
  Future<DateTime> _serviceDate({required bool isWeekday}) async {
    final today = _now();
    final base = DateTime(today.year, today.month, today.day);
    Set<String> holidays;
    try {
      holidays = await _holidays.getHolidayDates();
    } on DomainError catch (e, st) {
      await _logger.logError(e, st, reason: 'BusScheduleApiRepositoryImpl');
      // 祝日を取得できなくても、土日の判定だけで時刻表は表示できる。
      holidays = const {};
    }
    for (var i = 0; i < _searchDays; i++) {
      final date = base.add(Duration(days: i));
      final isDateWeekday =
          date.weekday <= DateTime.friday &&
          !holidays.contains(DateFormatter.date(date));
      if (isDateWeekday == isWeekday) return date;
    }
    return base;
  }

  static Duration _timeOfDay(Timestamp timestamp) {
    final local = timestamp.toDateTime().toLocal();
    return Duration(hours: local.hour, minutes: local.minute);
  }

  @override
  Future<String?> fetchSelectedStopId() => _fallback.fetchSelectedStopId();

  @override
  Future<void> saveSelectedStop(BusScheduleStop stop) =>
      _fallback.saveSelectedStop(stop);

  @override
  Future<bool> fetchInitialDirection() => _fallback.fetchInitialDirection();

  @override
  Future<void> saveDirection({required bool isTo}) =>
      _fallback.saveDirection(isTo: isTo);

  @override
  Future<bool> fetchInitialWeekday() => _fallback.fetchInitialWeekday();
}
