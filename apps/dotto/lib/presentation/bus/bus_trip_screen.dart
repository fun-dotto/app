import 'package:dotto/l10n/app_localizations.dart';
import 'package:dotto/l10n/app_localizations_ja.dart';
import 'package:dotto/presentation/bus/bus_timetable.dart';
import 'package:dotto/presentation/bus/bus_trip_stops_state.dart';
import 'package:dotto_design_system/component/dotto_app_bar.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// バス便の時刻表画面。
///
/// URL 上の便 ID から、その便の停車バス停を取得して表示する。
final class BusTripScreen extends HookConsumerWidget {
  const new({required this.id, super.key});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context) ?? AppLocalizationsJa();
    final state = ref.watch(busTripStopsStateProvider(id));

    return switch (state) {
      AsyncData(value: final stops?) => BusTimetableScreen(stops),
      AsyncData() => _BusMessage(message: l10n.busTripNotFound),
      AsyncError() => _BusMessage(message: l10n.busLoadError),
      _ => const Scaffold(body: Center(child: CircularProgressIndicator())),
    };
  }
}

final class _BusMessage extends StatelessWidget {
  const new({required this.message});
  final String message;
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context) ?? AppLocalizationsJa();
    return Scaffold(
      appBar: DottoAppBar(title: Text(l10n.busTimetableTitle)),
      body: Center(child: Text(message)),
    );
  }
}
