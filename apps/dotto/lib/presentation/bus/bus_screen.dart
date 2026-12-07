import 'dart:async';

import 'package:dotto/domain/entity/bus_landmark.dart';
import 'package:dotto/domain/entity/bus_schedule_stop.dart';
import 'package:dotto/domain/entity/bus_service_day.dart';
import 'package:dotto/domain/entity/bus_trip_summary.dart';
import 'package:dotto/domain/entity/flags.dart';
import 'package:dotto/extension/go_route_data_extension.dart';
import 'package:dotto/helper/date_formatter.dart';
import 'package:dotto/l10n/app_localizations.dart';
import 'package:dotto/l10n/app_localizations_ja.dart';
import 'package:dotto/presentation/bus/bus_initial_direction_state.dart';
import 'package:dotto/presentation/bus/bus_initial_weekday_state.dart';
import 'package:dotto/presentation/bus/bus_trips_state.dart';
import 'package:dotto/presentation/bus/selected_bus_stop_state.dart';
import 'package:dotto/presentation/common/feature_flag.dart';
import 'package:dotto/presentation/common/use_tab_controller.dart';
import 'package:dotto/router/routes/bus_routes.dart';
import 'package:dotto_design_system/component/content.dart';
import 'package:dotto_design_system/component/dotto_app_bar.dart';
import 'package:dotto_design_system/style/semantic_color.dart';
import 'package:flutter/rendering.dart' show ScrollCacheExtent;
import 'package:flutter_hooks/flutter_hooks.dart' hide useTabController;
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// 日付を選べる範囲 (今日からの日数)。
const _selectableDays = 365;

/// 日付をスワイプで切り替えるのに必要な横方向の速度。
const _swipeVelocityThreshold = 300.0;

final class BusScreen extends HookConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context) ?? AppLocalizationsJa();
    final useApi = ref.watch(featureFlagProvider(Flags.busApi));
    final selectedStopState = ref.watch(selectedBusStopStateProvider);
    final selectedStop = selectedStopState.value;
    final initialDirection = ref
        .watch(busInitialDirectionStateProvider)
        .asData
        ?.value;
    final initialWeekday = ref
        .watch(busInitialWeekdayStateProvider)
        .asData
        ?.value;
    // ユーザーが切り替えるまでは初期方向に従う。
    final selectedDirection = useState<bool?>(null);
    final hasChangedWeekday = useState(false);
    final isApplyingInitialWeekday = useRef(false);
    final isTo = selectedDirection.value ?? initialDirection ?? true;
    final myBusStopName = selectedStop?.name ?? '';
    final currentTime = useState(DateTime.now());
    final today = DateUtils.dateOnly(currentTime.value);
    final selectedDate = useState(today);
    final weekdayScrolled = useState(false);
    final holidayScrolled = useState(false);
    final dateScrolled = useState(false);
    final weekdayBusKey = useMemoized(GlobalKey.new);
    final holidayBusKey = useMemoized(GlobalKey.new);
    final dateBusKey = useMemoized(GlobalKey.new);
    final weekdayScrollController = useScrollController();
    final holidayScrollController = useScrollController();
    final dateScrollController = useScrollController();
    final tabController = useTabController(initialLength: 2);
    useEffect(() {
      if (initialWeekday != null && !hasChangedWeekday.value) {
        isApplyingInitialWeekday.value = true;
        tabController.index = initialWeekday ? 0 : 1;
        isApplyingInitialWeekday.value = false;
      }
      return null;
    }, [initialWeekday]);
    useEffect(() {
      void listener() {
        if (!isApplyingInitialWeekday.value) hasChangedWeekday.value = true;
      }

      tabController.addListener(listener);
      return () => tabController.removeListener(listener);
    }, [tabController]);
    useEffect(() {
      final timer = Timer.periodic(const Duration(seconds: 30), (_) {
        currentTime.value = DateTime.now();
      });
      return timer.cancel;
    }, const []);
    useEffect(() {
      weekdayScrolled.value = false;
      holidayScrolled.value = false;
      dateScrolled.value = false;
      return null;
    }, [isTo, selectedStop, selectedDate.value]);
    final firstDate = today;
    final lastDate = today.add(const Duration(days: _selectableDays));
    void selectDate(DateTime date) {
      if (date.isBefore(firstDate) || date.isAfter(lastDate)) return;
      selectedDate.value = date;
    }

    final fromCard = _BusStopCard(
      icon: isTo ? Icons.pin_drop : Icons.school,
      label: isTo ? myBusStopName : l10n.busUniversity,
      elevation: isTo ? 1 : 0,
      onTap: isTo
          ? () async {
              await const BusStopSelectRouteData().push<void>(context);
            }
          : null,
    );
    final toCard = _BusStopCard(
      icon: isTo ? Icons.school : Icons.pin_drop,
      label: isTo ? l10n.busUniversity : myBusStopName,
      elevation: isTo ? 0 : 1,
      onTap: isTo
          ? null
          : () async {
              await const BusStopSelectRouteData().push<void>(context);
            },
    );

    return Scaffold(
      appBar: DottoAppBar(
        title: Text(
          l10n.busTitle,
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(color: SemanticColor.light.accentPrimary),
        ),
        centerTitle: false,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(96),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () async {
                        selectedDirection.value = !isTo;
                        await ref
                            .read(busInitialDirectionStateProvider.notifier)
                            .saveDirection(isTo: !isTo);
                      },
                      icon: Icon(
                        Icons.swap_vert_outlined,
                        size: 24,
                        color: SemanticColor.light.labelSecondary,
                      ),
                    ),
                    Flexible(child: Column(children: [fromCard, toCard])),
                  ],
                ),
              ),
              if (useApi)
                _BusDateBar(
                  date: selectedDate.value,
                  firstDate: firstDate,
                  lastDate: lastDate,
                  onChanged: selectDate,
                )
              else
                TabBar(
                  dividerColor: SemanticColor.light.borderPrimary,
                  controller: tabController,
                  onTap: (_) => hasChangedWeekday.value = true,
                  tabs: [
                    Tab(text: l10n.busWeekday),
                    Tab(text: l10n.busHoliday),
                  ],
                ),
            ],
          ),
        ),
      ),
      body: switch (selectedStopState) {
        AsyncData(:final value) when useApi => GestureDetector(
          // ロード中・エラー時は子が中央の小さな Widget だけになるため、
          // 空白部分でもスワイプを受け付ける。
          behavior: HitTestBehavior.opaque,
          onHorizontalDragEnd: (details) {
            final velocity = details.primaryVelocity ?? 0;
            if (velocity.abs() < _swipeVelocityThreshold) return;
            // 左へスワイプで翌日、右へスワイプで前日へ移る。
            final offset = velocity < 0 ? 1 : -1;
            selectDate(DateUtils.addDaysToDate(selectedDate.value, offset));
          },
          child: _BusTripList(
            stop: value,
            isTo: isTo,
            day: BusServiceDay.date(selectedDate.value),
            currentTime: currentTime.value,
            shouldScrollToUpcoming: selectedDate.value == today,
            scrollController: dateScrollController,
            scrollKey: dateBusKey,
            hasScrolled: dateScrolled,
          ),
        ),
        AsyncData(:final value) => TabBarView(
          controller: tabController,
          children: [
            _BusTripList(
              stop: value,
              isTo: isTo,
              day: const BusServiceDay.schedule(isWeekday: true),
              currentTime: currentTime.value,
              scrollController: weekdayScrollController,
              scrollKey: weekdayBusKey,
              hasScrolled: weekdayScrolled,
            ),
            _BusTripList(
              stop: value,
              isTo: isTo,
              day: const BusServiceDay.schedule(isWeekday: false),
              currentTime: currentTime.value,
              scrollController: holidayScrollController,
              scrollKey: holidayBusKey,
              hasScrolled: holidayScrolled,
            ),
          ],
        ),
        AsyncError() => Center(child: Text(l10n.busError)),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

/// 表示する日付と、前日・翌日への切り替えボタン。
final class _BusDateBar extends StatelessWidget {
  const new({
    required this.date,
    required this.firstDate,
    required this.lastDate,
    required this.onChanged,
  });

  final DateTime date;
  final DateTime firstDate;
  final DateTime lastDate;
  final ValueChanged<DateTime> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context) ?? AppLocalizationsJa();
    final locale = Localizations.localeOf(context).toLanguageTag();
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: SemanticColor.light.borderPrimary),
        ),
      ),
      child: SizedBox(
        height: kToolbarHeight,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              tooltip: l10n.busPreviousDay,
              onPressed: date.isAfter(firstDate)
                  ? () => onChanged(DateUtils.addDaysToDate(date, -1))
                  : null,
              icon: const Icon(Icons.chevron_left),
            ),
            TextButton.icon(
              onPressed: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: date,
                  firstDate: firstDate,
                  lastDate: lastDate,
                );
                if (picked != null) onChanged(DateUtils.dateOnly(picked));
              },
              icon: const Icon(Icons.calendar_today, size: 16),
              label: Text(
                DateFormatter.dateWithDayOfWeek(date, locale: locale),
              ),
            ),
            IconButton(
              tooltip: l10n.busNextDay,
              onPressed: date.isBefore(lastDate)
                  ? () => onChanged(DateUtils.addDaysToDate(date, 1))
                  : null,
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
      ),
    );
  }
}

final class _BusTripList extends HookConsumerWidget {
  const new({
    required this.stop,
    required this.isTo,
    required this.day,
    required this.currentTime,
    required this.scrollController,
    required this.scrollKey,
    required this.hasScrolled,
    this.shouldScrollToUpcoming = true,
  });
  final BusScheduleStop stop;
  final bool isTo;
  final BusServiceDay day;
  final DateTime currentTime;
  final ScrollController scrollController;
  final GlobalKey scrollKey;
  final ValueNotifier<bool> hasScrolled;

  /// 今日以外の日付では、現在時刻以降の便へスクロールしない。
  final bool shouldScrollToUpcoming;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    useAutomaticKeepAlive();
    final l10n = AppLocalizations.of(context) ?? AppLocalizationsJa();
    final trips = ref.watch(
      busTripsStateProvider(stopId: stop.id, isTo: isTo, day: day),
    );
    return switch (trips) {
      AsyncData(:final value) => _BusTripListView(
        trips: value,
        stop: stop,
        isTo: isTo,
        currentTime: currentTime,
        shouldScrollToUpcoming: shouldScrollToUpcoming,
        scrollController: scrollController,
        scrollKey: scrollKey,
        hasScrolled: hasScrolled,
      ),
      AsyncError() => Center(child: Text(l10n.busError)),
      _ => const Center(child: CircularProgressIndicator()),
    };
  }
}

final class _BusTripListView extends HookWidget {
  const new({
    required this.trips,
    required this.stop,
    required this.isTo,
    required this.currentTime,
    required this.shouldScrollToUpcoming,
    required this.scrollController,
    required this.scrollKey,
    required this.hasScrolled,
  });
  final List<BusTripSummary> trips;
  final BusScheduleStop stop;
  final bool isTo;
  final DateTime currentTime;
  final bool shouldScrollToUpcoming;
  final ScrollController scrollController;
  final GlobalKey scrollKey;
  final ValueNotifier<bool> hasScrolled;
  @override
  Widget build(BuildContext context) {
    final now = Duration(hours: currentTime.hour, minutes: currentTime.minute);
    final upcoming = shouldScrollToUpcoming
        ? trips.indexWhere((trip) => trip.departureTime > now)
        : -1;
    useEffect(() {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!context.mounted || hasScrolled.value) return;
        final target = scrollKey.currentContext;
        if (target == null) return;
        hasScrolled.value = true;
        await Scrollable.ensureVisible(
          target,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
      });
      return null;
    }, [upcoming, isTo, stop, hasScrolled.value]);
    return DottoContentInsets(
      margin: false,
      builder: (_, insets) => ListView.separated(
        padding: insets + MediaQuery.paddingOf(context),
        scrollCacheExtent: const ScrollCacheExtent.pixels(10000),
        controller: scrollController,
        itemCount: trips.length,
        separatorBuilder: (_, _) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final trip = trips[index];
          return _BusTripTile(
            key: index == upcoming ? scrollKey : null,
            route: trip.route,
            beginTime: trip.departureTime,
            endTime: trip.arrivalTime,
            isTo: isTo,
            isKameda: trip.isFallback,
            myBusStopName: stop.name,
            onTap: trip.isServiceEnded
                ? null
                : () => BusTripRouteData(id: trip.id).openAsDetail(context),
          );
        },
      ),
    );
  }
}

final class _BusStopCard extends StatelessWidget {
  const new({
    required this.icon,
    required this.label,
    required this.elevation,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final double elevation;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final card = Card(
      elevation: elevation,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Row(
          spacing: 8,
          children: [
            Icon(icon, size: 16, color: SemanticColor.light.labelSecondary),
            Expanded(
              child: Text(
                label,
                style: Theme.of(context).textTheme.bodyMedium,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
    if (onTap == null) return card;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(4),
      splashColor: SemanticColor.light.borderPrimary,
      child: card,
    );
  }
}

final class _BusTripTile extends StatelessWidget {
  const new({
    required this.route,
    required this.beginTime,
    required this.endTime,
    required this.isTo,
    required this.isKameda,
    required this.myBusStopName,
    this.onTap,
    super.key,
  });

  final String route;
  final Duration beginTime;
  final Duration endTime;
  final bool isTo;
  final bool isKameda;
  final String myBusStopName;
  final VoidCallback? onTap;

  BusLandmark _busType() {
    if (['55', '55A', '55B', '55C', '55E', '55F'].contains(route)) {
      return BusLandmark.goryokaku;
    }
    if (route == '55G') return BusLandmark.syowa;
    if (route == '55H') return BusLandmark.kameda;
    return BusLandmark.other;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context) ?? AppLocalizationsJa();
    if (route == BusTripSummary.serviceEndedRoute) {
      return ListTile(title: Text(l10n.busServiceEnded));
    }
    final boardStop = isTo
        ? (isKameda ? l10n.busKameda : myBusStopName)
        : l10n.busUniversity;
    final alightStop = isTo
        ? l10n.busUniversity
        : (isKameda ? l10n.busKameda : myBusStopName);
    final tripType = _busType();
    final landmark = switch (tripType) {
      BusLandmark.kameda => l10n.busLandmarkKameda,
      BusLandmark.goryokaku => l10n.busLandmarkGoryokaku,
      BusLandmark.syowa => l10n.busLandmarkShowa,
      BusLandmark.other => '',
    };
    final directionText = tripType != BusLandmark.other
        ? (isTo ? l10n.busFromLandmark(landmark) : l10n.busToLandmark(landmark))
        : '';

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: [
                Text(
                  '${DateFormatter.busTime(beginTime)} → '
                  '${DateFormatter.busTime(endTime)}',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                Text(
                  directionText.isEmpty ? route : '$route $directionText',
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: SemanticColor.light.labelSecondary),
                ),
                Row(
                  spacing: 4,
                  children: [
                    Icon(
                      Icons.directions_bus,
                      size: 20,
                      color: SemanticColor.light.accentPrimary,
                    ),
                    Text(boardStop),
                    const Text('-'),
                    Text(alightStop),
                  ],
                ),
              ],
            ),
            Icon(
              Icons.chevron_right,
              color: SemanticColor.light.labelSecondary,
            ),
          ],
        ),
      ),
    );
  }
}
