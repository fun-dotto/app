import 'package:dotto/data/realtime_database_data_source.dart';

/// パスごとの値をメモリ上に持つ [RealtimeDatabaseDataSource]。
final class FakeRealtimeDatabaseDataSource
    implements RealtimeDatabaseDataSource {
  new([Map<String, Object?> values = const {}]) : values = {...values};
  final Map<String, Object?> values;

  @override
  Future<Object?> fetch(String path) async => values[path];
}
