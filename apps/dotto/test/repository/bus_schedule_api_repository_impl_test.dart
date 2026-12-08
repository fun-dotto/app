import 'package:dotto/data/bus_schedule_api_repository_impl.dart';
import 'package:dotto/data/bus_schedule_repository_impl.dart';
import 'package:dotto/data/preference_data_source.dart';
import 'package:dotto/domain/entity/bus_service_day.dart';
import 'package:dotto_app_api/app/v1/bus_route.pb.dart' as api;
import 'package:dotto_app_api/app/v1/bus_stop.connect.client.dart';
import 'package:dotto_app_api/app/v1/bus_stop.connect.spec.dart';
import 'package:dotto_app_api/app/v1/bus_stop.pb.dart' as api;
import 'package:dotto_app_api/app/v1/bus_timetable_stop.connect.client.dart';
import 'package:dotto_app_api/app/v1/bus_timetable_stop.connect.spec.dart';
import 'package:dotto_app_api/app/v1/bus_timetable_stop.pb.dart' as api;
import 'package:dotto_app_api/app/v1/bus_trip.connect.client.dart';
import 'package:dotto_app_api/app/v1/bus_trip.connect.spec.dart';
import 'package:dotto_app_api/app/v1/bus_trip.pb.dart' as api;
import 'package:flutter_test/flutter_test.dart';
import 'package:protobuf/well_known_types/google/protobuf/timestamp.pb.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/fake_app_api_transport.dart';
import '../helpers/fake_bus_schedule.dart';
import '../helpers/fake_holiday_data_source.dart';
import '../helpers/fake_location_data_source.dart';
import '../helpers/fake_logger.dart';
import '../helpers/fake_realtime_database_data_source.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  // 2026-10-08 (木) を基準日とする。
  final weekday = DateTime(2026, 10, 8);
  final holiday = DateTime(2026, 10, 10);
  final kameda = api.BusStop(id: '14013', name: '亀田支所前');
  final fun = api.BusStop(id: '14023', name: 'はこだて未来大学');
  final selected = api.BusStop(id: '1', name: '選択バス停');

  Timestamp at(DateTime date, int h, int m) =>
      Timestamp.fromDateTime(date.add(Duration(hours: h, minutes: m)));

  FakeAppApiTransport transport() => FakeAppApiTransport()
    ..on(
      BusStopService.listBusStops,
      (_) => api.ListBusStopsResponse(busStops: [kameda, fun, selected]),
    )
    ..on(BusTripService.listBusTrips, (req) {
      final date = DateTime(req.date.year, req.date.month, req.date.day);
      return api.ListBusTripsResponse(
        busTrips: [
          // 選択バス停を経由しない便は亀田支所前で乗車する。
          api.BusTrip(
            id: 'late',
            departureTime: at(date, 9, 0),
            arrivalTime: at(date, 9, 20),
            route: api.BusRoute(id: 'r55', name: '55'),
            stops: [kameda, fun],
          ),
          api.BusTrip(
            id: 'early',
            departureTime: at(date, 8, 0),
            arrivalTime: at(date, 8, 30),
            route: api.BusRoute(id: 'r55A', name: '55A'),
            stops: [selected, fun],
          ),
        ],
      );
    })
    ..on(BusTimetableStopService.listBusTimetableStops, (req) {
      if (req.tripId != 'early') {
        return api.ListBusTimetableStopsResponse();
      }
      return api.ListBusTimetableStopsResponse(
        busTimetableStops: [
          api.BusTimetableStop(
            tripId: req.tripId,
            stop: fun,
            departureTime: at(weekday, 8, 30),
          ),
          api.BusTimetableStop(
            tripId: req.tripId,
            stop: selected,
            departureTime: at(weekday, 8, 0),
          ),
        ],
      );
    });

  BusScheduleApiRepositoryImpl repository(FakeAppApiTransport t) {
    final holidays = FakeHolidayDataSource();
    DateTime now() => weekday;
    return BusScheduleApiRepositoryImpl(
      BusStopServiceClient(t),
      BusTripServiceClient(t),
      BusTimetableStopServiceClient(t),
      holidays,
      now,
      BusScheduleRepositoryImpl(
        FakeRealtimeDatabaseDataSource(fakeBusSchedule()),
        PreferenceDataSource(SharedPreferences.getInstance()),
        FakeLocationDataSource(),
        holidays,
        now,
        FakeLogger(),
      ),
      FakeLogger(),
    );
  }

  test('バス停一覧を取得し、大学は選択できないバス停とする', () async {
    final stops = await repository(transport()).fetchStops();

    expect(stops.map((s) => s.id), ['14013', '14023', '1']);
    expect(stops.where((s) => s.selectable ?? true).map((s) => s.id), [
      '14013',
      '1',
    ]);
  });

  test('選択バス停・方向・平日の日付を指定して便を1回で取得する', () async {
    final t = transport();

    await repository(t).fetchTrips(
      stopId: '1',
      isTo: true,
      day: const BusServiceDay.schedule(isWeekday: true),
    );

    final requests = t.requests[BusTripService.listBusTrips.procedure]!
        .cast<api.ListBusTripsRequest>();
    final request = requests.single;
    expect(
      DateTime(request.date.year, request.date.month, request.date.day),
      weekday,
    );
    expect(request.stopId, '1');
    expect(
      request.direction,
      api.BusTripDirection.BUS_TRIP_DIRECTION_TO_UNIVERSITY,
    );
    expect(
      t.requests[BusTimetableStopService.listBusTimetableStops.procedure],
      isNull,
    );
  });

  test('休日ダイヤは直近の休日の日付で取得する', () async {
    final t = transport();

    await repository(t).fetchTrips(
      stopId: '1',
      isTo: false,
      day: const BusServiceDay.schedule(isWeekday: false),
    );

    final request = t.requests[BusTripService.listBusTrips.procedure]!
        .cast<api.ListBusTripsRequest>()
        .single;
    expect(
      DateTime(request.date.year, request.date.month, request.date.day),
      holiday,
    );
    expect(
      request.direction,
      api.BusTripDirection.BUS_TRIP_DIRECTION_FROM_UNIVERSITY,
    );
  });

  test('便を乗車時刻順に並べ、選択バス停以外で乗車する便を区別する', () async {
    final trips = await repository(transport()).fetchTrips(
      stopId: '1',
      isTo: true,
      day: const BusServiceDay.schedule(isWeekday: true),
    );

    expect(trips.map((t) => t.id), ['early', 'late']);
    expect(trips.first.route, '55A');
    expect(trips.first.departureTime, const Duration(hours: 8));
    expect(trips.first.arrivalTime, const Duration(hours: 8, minutes: 30));
    expect(trips.map((t) => t.isFallback), [false, true]);
  });

  test('便の停車バス停を時刻順に取得する', () async {
    final stops = await repository(transport()).fetchTripStops('early');

    expect(stops?.map((s) => s.stop.id), ['1', '14023']);
    expect(stops?.first.time, const Duration(hours: 8));
  });

  test('停車情報のない便は見つからないものとして扱う', () async {
    expect(await repository(transport()).fetchTripStops('unknown'), isNull);
  });

  test('日付を指定した場合はその日付で便を取得する', () async {
    final t = transport();
    final date = DateTime(2026, 12, 24);

    await repository(t)
        .fetchTrips(stopId: '1', isTo: true, day: BusServiceDay.date(date));

    final request = t.requests[BusTripService.listBusTrips.procedure]!
        .cast<api.ListBusTripsRequest>()
        .single;
    expect(
      DateTime(request.date.year, request.date.month, request.date.day),
      date,
    );
  });
}
