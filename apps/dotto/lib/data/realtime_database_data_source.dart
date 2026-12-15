import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'realtime_database_data_source.g.dart';

@Riverpod(keepAlive: true)
FirebaseDatabase realtimeDatabaseClient(Ref ref) =>
    FirebaseDatabase.instanceFor(
      app: Firebase.app(),
      databaseURL: 'https://swift2023groupc-default-rtdb.asia-southeast1.firebasedatabase.app',
    );
@riverpod
RealtimeDatabaseDataSource realtimeDatabaseDataSource(Ref ref) =>
    FirebaseRealtimeDatabaseDataSource(
      ref.watch(realtimeDatabaseClientProvider),
    );

/// Realtime Database の読み取り境界。
abstract interface class RealtimeDatabaseDataSource {
  /// [path] の値を返す。値が存在しない場合は null を返す。
  Future<Object?> fetch(String path);
}

final class FirebaseRealtimeDatabaseDataSource
    implements RealtimeDatabaseDataSource {
  const new(this._database);
  final FirebaseDatabase _database;

  @override
  Future<Object?> fetch(String path) async =>
      (await _database.ref().child(path).get()).value;
}
