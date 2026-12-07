import 'dart:async';

import 'package:dotto/data/app_api_transport.dart';
import 'package:dotto/data/clock.dart';
import 'package:dotto/data/holiday_data_source.dart';
import 'package:dotto/data/location_data_source.dart';
import 'package:dotto/data/realtime_database_data_source.dart';
import 'package:dotto/data/remote_config_data_source.dart';
import 'package:dotto/domain/entity/bus_service_day.dart';
import 'package:dotto/domain/entity/bus_trip_id.dart';
import 'package:dotto/domain/entity/domain_error.dart';
import 'package:dotto/presentation/bus/bus_initial_direction_state.dart';
import 'package:dotto/presentation/bus/bus_initial_weekday_state.dart';
import 'package:dotto/presentation/bus/bus_screen.dart';
import 'package:dotto/presentation/bus/bus_stops_state.dart';
import 'package:dotto/presentation/bus/bus_trip_screen.dart';
import 'package:dotto/presentation/bus/bus_trip_stops_state.dart';
import 'package:dotto/presentation/bus/bus_trips_state.dart';
import 'package:dotto/presentation/bus/selected_bus_stop_state.dart';
import 'package:dotto_app_api/app/v1/bus_route.pb.dart' as api;
import 'package:dotto_app_api/app/v1/bus_stop.connect.spec.dart';
import 'package:dotto_app_api/app/v1/bus_stop.pb.dart' as api;
import 'package:dotto_app_api/app/v1/bus_trip.connect.spec.dart';
import 'package:dotto_app_api/app/v1/bus_trip.pb.dart' as api;
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:hooks_riverpod/misc.dart' show Override;
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fake_app_api_transport.dart';
import '../../helpers/fake_bus_schedule.dart';
import '../../helpers/fake_holiday_data_source.dart';
import '../../helpers/fake_location_data_source.dart';
import '../../helpers/fake_realtime_database_data_source.dart';
import '../../helpers/fake_remote_config_data_source.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  ProviderContainer createContainer(_BusFakes source) {
    final container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        ...source.overrides,
        remoteConfigDataSourceProvider.overrideWithValue(
          FakeRemoteConfigDataSource(),
        ),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  testWidgets('画面内で方向を切り替えられる', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ..._BusFakes().overrides,
          remoteConfigDataSourceProvider.overrideWithValue(
            FakeRemoteConfigDataSource(),
          ),
        ],
        child: const MaterialApp(home: BusScreen()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('08:00 → 08:30'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.swap_vert_outlined));
    await tester.pumpAndSettle();
    expect(find.text('08:00 → 08:30'), findsNothing);
  });

  testWidgets('方向変更後に位置情報が届いてもユーザーの選択を維持する', (tester) async {
    final location = Completer<bool?>();
    final source = _BusFakes()
      ..locationSource.nearUniversityResult = location.future;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...source.overrides,
          remoteConfigDataSourceProvider.overrideWithValue(
            FakeRemoteConfigDataSource(),
          ),
        ],
        child: const MaterialApp(home: BusScreen()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('08:00 → 08:30'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.swap_vert_outlined));
    await tester.pumpAndSettle();
    expect(find.text('08:00 → 08:30'), findsNothing);

    location.complete(false);
    await tester.pumpAndSettle();

    expect(find.text('08:00 → 08:30'), findsNothing);
  });

  testWidgets('休日タブ選択後に祝日情報が届いても選択を維持する', (tester) async {
    final holidays = Completer<Set<String>>();
    final source = _BusFakes()
      ..holidaySource.holidayDatesResult = holidays.future;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...source.overrides,
          remoteConfigDataSourceProvider.overrideWithValue(
            FakeRemoteConfigDataSource(),
          ),
        ],
        child: const MaterialApp(home: BusScreen()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('08:00 → 08:30'), findsOneWidget);
    await tester.tap(find.text('休日'));
    await tester.pumpAndSettle();
    expect(find.text('08:00 → 08:30'), findsNothing);

    holidays.complete({});
    await tester.pumpAndSettle();

    expect(find.text('08:00 → 08:30'), findsNothing);
  });

  testWidgets('スワイプで休日へ移動した後も遅れて届く初期値を適用しない', (tester) async {
    final holidays = Completer<Set<String>>();
    final source = _BusFakes()
      ..holidaySource.holidayDatesResult = holidays.future;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...source.overrides,
          remoteConfigDataSourceProvider.overrideWithValue(
            FakeRemoteConfigDataSource(),
          ),
        ],
        child: const MaterialApp(home: BusScreen()),
      ),
    );
    await tester.pumpAndSettle();
    await tester.drag(find.byType(TabBarView), const Offset(-700, 0));
    await tester.pumpAndSettle();
    expect(find.text('08:00 → 08:30'), findsNothing);

    holidays.complete({});
    await tester.pumpAndSettle();

    expect(find.text('08:00 → 08:30'), findsNothing);
  });

  testWidgets('不正な便IDでは見つからない案内を表示する', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ..._BusFakes().overrides,
          remoteConfigDataSourceProvider.overrideWithValue(
            FakeRemoteConfigDataSource(),
          ),
        ],
        child: const MaterialApp(home: BusTripScreen(id: 'invalid')),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('この便の情報が見つかりませんでした。'), findsOneWidget);
  });

  test('便IDから乗降時刻と乗り場を取得できる', () async {
    final container = createContainer(_BusFakes());
    final stops = await container.read(
      busTripStopsStateProvider(
        const BusTripId(isTo: true, isWeekday: true, index: 0).value,
      ).future,
    );
    expect(stops?.first.time, const Duration(hours: 8));
    expect(stops?.first.terminal, 2);
    expect(stops?.last.time, const Duration(hours: 8, minutes: 30));
  });

  test('選択バス停を経由しない便は亀田支所前で乗降する', () async {
    final container = createContainer(_BusFakes());
    final trips = await container.read(
      busTripsStateProvider(
        stopId: '1',
        isTo: true,
        day: const BusServiceDay.schedule(isWeekday: true),
      ).future,
    );
    expect(trips.single.route, '55');
    expect(trips.single.departureTime, const Duration(hours: 8));
    expect(trips.single.arrivalTime, const Duration(hours: 8, minutes: 30));
    expect(trips.single.isFallback, isTrue);
  });

  test('選択バス停を保存して次回の画面表示で復元できる', () async {
    final source = _BusFakes();
    final container = createContainer(source);
    final subscription = container.listen(
      selectedBusStopStateProvider,
      (_, _) {},
    );
    addTearDown(subscription.close);
    final stops = await container.read(busStopsStateProvider.future);
    await container.read(selectedBusStopStateProvider.future);
    final stop = stops.last;
    await container
        .read(selectedBusStopStateProvider.notifier)
        .selectBusStop(stop);
    expect(container.read(selectedBusStopStateProvider).value, stop);
    final nextContainer = createContainer(source);
    expect(await nextContainer.read(selectedBusStopStateProvider.future), stop);
  });

  test('祝日は休日ダイヤで大学付近では大学発を初期表示する', () async {
    final source = _BusFakes()
      ..holidaySource.holidays = {'2026-10-08'}
      ..locationSource.isNear = true;
    final container = createContainer(source);
    expect(
      await container.read(busInitialWeekdayStateProvider.future),
      isFalse,
    );
    expect(
      await container.read(busInitialDirectionStateProvider.future),
      isFalse,
    );
  });

  testWidgets('位置情報を取得できない場合は最後に選択した方向を初期表示する', (tester) async {
    final source = _BusFakes()..locationSource.isNear = null;
    Future<void> openBusScreen() async {
      await tester.pumpWidget(
        ProviderScope(
          key: UniqueKey(),
          overrides: [
            ...source.overrides,
            remoteConfigDataSourceProvider.overrideWithValue(
              FakeRemoteConfigDataSource(),
            ),
          ],
          child: const MaterialApp(home: BusScreen()),
        ),
      );
      await tester.pumpAndSettle();
    }

    await openBusScreen();
    expect(find.text('08:00 → 08:30'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.swap_vert_outlined));
    await tester.pumpAndSettle();

    await openBusScreen();

    expect(find.text('08:00 → 08:30'), findsNothing);
  });

  test('未登録バス停を参照する時刻表はドメインエラーになる', () async {
    final source = _BusFakes(hasInvalidTrip: true);
    final container = createContainer(source);
    await expectLater(
      container.read(busStopsStateProvider.future),
      throwsA(isA<DomainError>()),
    );
  });

  test('不正な便IDと範囲外の便IDは対象便を返さない', () async {
    final container = createContainer(_BusFakes());
    expect(BusTripId.tryParse('to_fun-weekday--1'), isNull);
    expect(BusTripId.tryParse('unknown-weekday-0'), isNull);
    expect(
      await container.read(
        busTripStopsStateProvider(
          const BusTripId(isTo: true, isWeekday: true, index: 9).value,
        ).future,
      ),
      isNull,
    );
  });

  testWidgets('APIから取得する場合は日付を前後に切り替えて便を取得する', (tester) async {
    final transport = FakeAppApiTransport()
      ..on(
        BusStopService.listBusStops,
        (_) => api.ListBusStopsResponse(
          busStops: [api.BusStop(id: '14013', name: '亀田支所前')],
        ),
      )
      ..on(
        BusTripService.listBusTrips,
        (_) => api.ListBusTripsResponse(
          busTrips: [
            api.BusTrip(
              id: 'trip',
              route: api.BusRoute(name: '55'),
            ),
          ],
        ),
      );
    final remoteConfig = FakeRemoteConfigDataSource()..values['bus_api'] = true;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ..._BusFakes().overrides,
          remoteConfigDataSourceProvider.overrideWithValue(remoteConfig),
          appApiTransportProvider.overrideWithValue(transport),
        ],
        child: const MaterialApp(home: BusScreen()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('平日'), findsNothing);

    await tester.tap(find.byTooltip('次の日'));
    await tester.pumpAndSettle();

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dates = transport.requests[BusTripService.listBusTrips.procedure]!
        .cast<api.ListBusTripsRequest>()
        .map((r) => DateTime(r.date.year, r.date.month, r.date.day));
    expect(dates, [today, today.add(const Duration(days: 1))]);
  });
}

/// バス機能が依存する外部境界のフェイクをまとめたもの。
final class _BusFakes {
  new({bool hasInvalidTrip = false})
    : database = FakeRealtimeDatabaseDataSource(
        fakeBusSchedule(hasInvalidTrip: hasInvalidTrip),
      );

  final FakeRealtimeDatabaseDataSource database;
  final locationSource = FakeLocationDataSource();
  final holidaySource = FakeHolidayDataSource();

  // 2026-10-08 (木) を現在日時とする。
  static final _now = DateTime(2026, 10, 8);

  List<Override> get overrides => [
    realtimeDatabaseDataSourceProvider.overrideWithValue(database),
    locationDataSourceProvider.overrideWithValue(locationSource),
    holidayDataSourceProvider.overrideWithValue(holidaySource),
    clockProvider.overrideWithValue(() => _now),
  ];
}
