import 'package:freezed_annotation/freezed_annotation.dart';

part 'bus_schedule_stop.freezed.dart';

@freezed
abstract class BusScheduleStop with _$BusScheduleStop {
  const factory({
    required String id,
    required String name,
    required List<String> routeList,
    bool? reverse,
    bool? selectable,
  }) = _BusScheduleStop;
  static const universityId = '14023';
  static const defaultId = '14013';

  /// バス停一覧に亀田支所前が含まれない場合に用いる既定のバス停。
  static const defaultStop = BusScheduleStop(
    id: defaultId,
    name: '亀田支所前',
    routeList: ['50', '55', '55A', '55B', '55C', '55E', '55F', '55G', '55H'],
  );

  /// [id] のバス停を [stops] から探す。
  ///
  /// 未選択や一覧に存在しない場合は、亀田支所前を返す。
  static BusScheduleStop selectFrom(List<BusScheduleStop> stops, String? id) {
    BusScheduleStop? find(String target) =>
        stops.where((s) => s.id == target).firstOrNull;
    return (id == null ? null : find(id)) ?? find(defaultId) ?? defaultStop;
  }
}
