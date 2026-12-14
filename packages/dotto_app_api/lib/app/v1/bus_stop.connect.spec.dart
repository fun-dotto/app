//
//  Generated code. Do not modify.
//  source: app/v1/bus_stop.proto
//

import "package:connectrpc/connect.dart" as connect;
import "bus_stop.pb.dart" as appv1bus_stop;

/// バス停を提供する。
abstract final class BusStopService {
  /// Fully-qualified name of the BusStopService service.
  static const name = 'app.v1.BusStopService';

  /// バス停の一覧を取得する。
  static const listBusStops = connect.Spec(
    '/$name/ListBusStops',
    connect.StreamType.unary,
    appv1bus_stop.ListBusStopsRequest.new,
    appv1bus_stop.ListBusStopsResponse.new,
  );
}
