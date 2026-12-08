import 'package:dotto/data/holiday_data_source.dart';

final class FakeHolidayDataSource implements HolidayDataSource {
  Set<String> holidays = {};

  /// 設定されている場合は [holidays] より優先して返す。
  Future<Set<String>>? holidayDatesResult;

  @override
  Future<Set<String>> getHolidayDates() =>
      holidayDatesResult ?? Future.syncValue(holidays);
}
