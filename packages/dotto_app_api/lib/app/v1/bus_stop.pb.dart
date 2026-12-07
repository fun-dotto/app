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

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

/// バス停。
class BusStop extends $pb.GeneratedMessage {
  factory BusStop({
    $core.String? id,
    $core.String? name,
  }) {
    final result = BusStop._();
    if (id != null) result.id = id;
    if (name != null) result.name = name;
    return result;
  }

  BusStop._();

  factory BusStop.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      BusStop()..mergeFromBuffer(data, registry);
  factory BusStop.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      BusStop()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'BusStop',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'app.v1'),
      createEmptyInstance: BusStop.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'name')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  BusStop clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  BusStop copyWith(void Function(BusStop) updates) =>
      super.copyWith((message) => updates(message as BusStop)) as BusStop;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use BusStop() / BusStop.new instead')
  static BusStop create() => BusStop._();
  static $pb.GeneratedMessage $_createMessage() => BusStop._();
  @$core.override
  BusStop createEmptyInstance() => BusStop._();
  @$core.pragma('dart2js:noInline')
  static BusStop getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<BusStop>(BusStop.$_createMessage);
  static BusStop? _defaultInstance;

  /// ID。
  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  /// バス停名。
  @$pb.TagNumber(2)
  $core.String get name => $_getSZ(1);
  @$pb.TagNumber(2)
  set name($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasName() => $_has(1);
  @$pb.TagNumber(2)
  void clearName() => $_clearField(2);
}

/// ListBusStops の Request。
class ListBusStopsRequest extends $pb.GeneratedMessage {
  factory ListBusStopsRequest() => ListBusStopsRequest._();

  ListBusStopsRequest._();

  factory ListBusStopsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListBusStopsRequest()..mergeFromBuffer(data, registry);
  factory ListBusStopsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListBusStopsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListBusStopsRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'app.v1'),
      createEmptyInstance: ListBusStopsRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListBusStopsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListBusStopsRequest copyWith(void Function(ListBusStopsRequest) updates) =>
      super.copyWith((message) => updates(message as ListBusStopsRequest))
          as ListBusStopsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use ListBusStopsRequest() / ListBusStopsRequest.new instead')
  static ListBusStopsRequest create() => ListBusStopsRequest._();
  static $pb.GeneratedMessage $_createMessage() => ListBusStopsRequest._();
  @$core.override
  ListBusStopsRequest createEmptyInstance() => ListBusStopsRequest._();
  @$core.pragma('dart2js:noInline')
  static ListBusStopsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListBusStopsRequest>(
          ListBusStopsRequest.$_createMessage);
  static ListBusStopsRequest? _defaultInstance;
}

/// ListBusStops の Response。
class ListBusStopsResponse extends $pb.GeneratedMessage {
  factory ListBusStopsResponse({
    $core.Iterable<BusStop>? busStops,
  }) {
    final result = ListBusStopsResponse._();
    if (busStops != null) result.busStops.addAll(busStops);
    return result;
  }

  ListBusStopsResponse._();

  factory ListBusStopsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListBusStopsResponse()..mergeFromBuffer(data, registry);
  factory ListBusStopsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListBusStopsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListBusStopsResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'app.v1'),
      createEmptyInstance: ListBusStopsResponse.$_createMessage)
    ..pPM<BusStop>(1, _omitFieldNames ? '' : 'busStops',
        subBuilder: BusStop.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListBusStopsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListBusStopsResponse copyWith(void Function(ListBusStopsResponse) updates) =>
      super.copyWith((message) => updates(message as ListBusStopsResponse))
          as ListBusStopsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ListBusStopsResponse() / ListBusStopsResponse.new instead')
  static ListBusStopsResponse create() => ListBusStopsResponse._();
  static $pb.GeneratedMessage $_createMessage() => ListBusStopsResponse._();
  @$core.override
  ListBusStopsResponse createEmptyInstance() => ListBusStopsResponse._();
  @$core.pragma('dart2js:noInline')
  static ListBusStopsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListBusStopsResponse>(
          ListBusStopsResponse.$_createMessage);
  static ListBusStopsResponse? _defaultInstance;

  /// バス停の一覧。
  @$pb.TagNumber(1)
  $pb.PbList<BusStop> get busStops => $_getList(0);
}

/// バス停を提供する。
class BusStopServiceApi {
  final $pb.RpcClient _client;

  BusStopServiceApi(this._client);

  /// バス停の一覧を取得する。
  $async.Future<ListBusStopsResponse> listBusStops(
          $pb.ClientContext? ctx, ListBusStopsRequest request) =>
      _client.invoke<ListBusStopsResponse>(ctx, 'BusStopService',
          'ListBusStops', request, ListBusStopsResponse());
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
