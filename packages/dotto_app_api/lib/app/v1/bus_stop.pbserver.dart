// This is a generated file - do not edit.
//
// Generated from app/v1/bus_stop.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:async' as $async;
import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

import 'bus_stop.pb.dart' as $0;
import 'bus_stop.pbjson.dart';

export 'bus_stop.pb.dart';

abstract class BusStopServiceBase extends $pb.GeneratedService {
  $async.Future<$0.ListBusStopsResponse> listBusStops(
      $pb.ServerContext ctx, $0.ListBusStopsRequest request);

  $pb.GeneratedMessage createRequest($core.String methodName) {
    switch (methodName) {
      case 'ListBusStops':
        return $0.ListBusStopsRequest();
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $async.Future<$pb.GeneratedMessage> handleCall($pb.ServerContext ctx,
      $core.String methodName, $pb.GeneratedMessage request) {
    switch (methodName) {
      case 'ListBusStops':
        return listBusStops(ctx, request as $0.ListBusStopsRequest);
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $core.Map<$core.String, $core.dynamic> get $json => BusStopServiceBase$json;
  $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
      get $messageJson => BusStopServiceBase$messageJson;
}
