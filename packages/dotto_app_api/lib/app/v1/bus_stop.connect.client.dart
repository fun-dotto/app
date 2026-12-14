//
//  Generated code. Do not modify.
//  source: app/v1/bus_stop.proto
//

import "package:connectrpc/connect.dart" as connect;
import "bus_stop.pb.dart" as appv1bus_stop;
import "bus_stop.connect.spec.dart" as specs;

/// バス停を提供する。
extension type BusStopServiceClient (connect.Transport _transport) {
  /// バス停の一覧を取得する。
  Future<appv1bus_stop.ListBusStopsResponse> listBusStops(
    appv1bus_stop.ListBusStopsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.BusStopService.listBusStops,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }
}
