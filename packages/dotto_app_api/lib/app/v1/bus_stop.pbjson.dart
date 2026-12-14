// This is a generated file - do not edit.
//
// Generated from app/v1/bus_stop.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports
// ignore_for_file: unused_import

import 'dart:convert' as $convert;
import 'dart:core' as $core;
import 'dart:typed_data' as $typed_data;

@$core.Deprecated('Use busStopDescriptor instead')
const BusStop$json = {
  '1': 'BusStop',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '8': {}, '10': 'id'},
    {'1': 'name', '3': 2, '4': 1, '5': 9, '8': {}, '10': 'name'},
  ],
};

/// Descriptor for `BusStop`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List busStopDescriptor = $convert.base64Decode(
    'CgdCdXNTdG9wEhMKAmlkGAEgASgJQgPgQQNSAmlkEhcKBG5hbWUYAiABKAlCA+BBA1IEbmFtZQ'
    '==');

@$core.Deprecated('Use listBusStopsRequestDescriptor instead')
const ListBusStopsRequest$json = {
  '1': 'ListBusStopsRequest',
};

/// Descriptor for `ListBusStopsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listBusStopsRequestDescriptor =
    $convert.base64Decode('ChNMaXN0QnVzU3RvcHNSZXF1ZXN0');

@$core.Deprecated('Use listBusStopsResponseDescriptor instead')
const ListBusStopsResponse$json = {
  '1': 'ListBusStopsResponse',
  '2': [
    {
      '1': 'bus_stops',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.app.v1.BusStop',
      '10': 'busStops'
    },
  ],
};

/// Descriptor for `ListBusStopsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listBusStopsResponseDescriptor = $convert.base64Decode(
    'ChRMaXN0QnVzU3RvcHNSZXNwb25zZRIsCglidXNfc3RvcHMYASADKAsyDy5hcHAudjEuQnVzU3'
    'RvcFIIYnVzU3RvcHM=');

const $core.Map<$core.String, $core.dynamic> BusStopServiceBase$json = {
  '1': 'BusStopService',
  '2': [
    {
      '1': 'ListBusStops',
      '2': '.app.v1.ListBusStopsRequest',
      '3': '.app.v1.ListBusStopsResponse'
    },
  ],
};

@$core.Deprecated('Use busStopServiceDescriptor instead')
const $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
    BusStopServiceBase$messageJson = {
  '.app.v1.ListBusStopsRequest': ListBusStopsRequest$json,
  '.app.v1.ListBusStopsResponse': ListBusStopsResponse$json,
  '.app.v1.BusStop': BusStop$json,
};

/// Descriptor for `BusStopService`. Decode as a `google.protobuf.ServiceDescriptorProto`.
final $typed_data.Uint8List busStopServiceDescriptor = $convert.base64Decode(
    'Cg5CdXNTdG9wU2VydmljZRJJCgxMaXN0QnVzU3RvcHMSGy5hcHAudjEuTGlzdEJ1c1N0b3BzUm'
    'VxdWVzdBocLmFwcC52MS5MaXN0QnVzU3RvcHNSZXNwb25zZQ==');
