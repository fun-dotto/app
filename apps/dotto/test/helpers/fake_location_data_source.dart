import 'package:dotto/data/location_data_source.dart';

final class FakeLocationDataSource implements LocationDataSource {
  /// null の場合は位置情報を取得できない状態を表す。
  bool? isNear = false;

  /// 設定されている場合は [isNear] より優先して返す。
  Future<bool?>? nearUniversityResult;

  @override
  Future<bool?> isNearUniversity() =>
      nearUniversityResult ?? Future.syncValue(isNear);

  @override
  Future<bool> requestLocationPermission() async => isNear != null;
}
