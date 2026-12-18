/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member
// ignore_for_file: dead_code, unnecessary_type_check

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:serverpod_auth_core_client/serverpod_auth_core_client.dart'
    as _iacc;
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart'
    as _iaic;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'package:split_smart_client/src/protocol/expenses/expense.dart'
    as _im81wtrb;
import 'package:split_smart_client/src/protocol/members/member_profile.dart'
    as _iiyk2swh;
import 'package:split_smart_client/src/protocol/settlements/settlement.dart'
    as _ifaqmot9;
import 'expenses/expense.dart' as _irrz92md;
import 'greetings/greeting.dart' as _izw8z7ou;
import 'groups/group.dart' as _i9ztykbt;
import 'members/member_profile.dart' as _iz33r6vw;
import 'settlements/settlement.dart' as _ivv23faz;
export 'expenses/expense.dart';
export 'greetings/greeting.dart';
export 'groups/group.dart';
export 'members/member_profile.dart';
export 'settlements/settlement.dart';
export 'client.dart';

class Protocol extends _isc.SerializationManager
    implements _isc.ProtocolDeserializationProvider {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._().._registerHostProtocols();

  @override
  _isc.ProtocolDeserialization get deserializationMetadata =>
      _isc.ProtocolDeserialization.cached(
        this,
        types: const [
          _isc.getType<_irrz92md.Expense>,
          _isc.getType<_izw8z7ou.Greeting>,
          _isc.getType<_i9ztykbt.Group>,
          _isc.getType<_iz33r6vw.MemberProfile>,
          _isc.getType<_ivv23faz.Settlement>,
          _isc.getType<_irrz92md.Expense?>,
          _isc.getType<_izw8z7ou.Greeting?>,
          _isc.getType<_i9ztykbt.Group?>,
          _isc.getType<_iz33r6vw.MemberProfile?>,
          _isc.getType<_ivv23faz.Settlement?>,
          _isc.getType<List<String>>,
          _isc.getType<List<_im81wtrb.Expense>>,
          _isc.getType<List<_iiyk2swh.MemberProfile>>,
          _isc.getType<List<_ifaqmot9.Settlement>>,
        ],
        modules: const [
          _iaic.Protocol.new,
          _iacc.Protocol.new,
        ],
        classNames: const [
          'Expense',
          'Greeting',
          'Group',
          'MemberProfile',
          'Settlement',
        ],
      );

  static String? getClassNameFromObjectJson(dynamic data) =>
      _isc.ProtocolDeserialization.readClassName(data);

  @override
  T deserialize<T>(
    dynamic data, [
    Type? t,
  ]) {
    t ??= T;
    final rawDataClassName = _isc.ProtocolDeserialization.readClassName(data);
    final dataClassName = rawDataClassName;
    if (dataClassName != null && dataClassName != getClassNameForType(t)) {
      try {
        return deserializeByClassName({
          'className': dataClassName,
          'data': data,
        });
      } on _isc.DeserializationClassNameNotFoundException catch (_) {
        // If the className is not recognized (e.g., older client receiving
        // data with a new subtype), fall back to deserializing without the
        // className, using the expected type T.
      }
    }

    if (t == _irrz92md.Expense) {
      return _irrz92md.Expense.fromJson(data) as T;
    }
    if (t == _izw8z7ou.Greeting) {
      return _izw8z7ou.Greeting.fromJson(data) as T;
    }
    if (t == _i9ztykbt.Group) {
      return _i9ztykbt.Group.fromJson(data) as T;
    }
    if (t == _iz33r6vw.MemberProfile) {
      return _iz33r6vw.MemberProfile.fromJson(data) as T;
    }
    if (t == _ivv23faz.Settlement) {
      return _ivv23faz.Settlement.fromJson(data) as T;
    }
    if (t == _isc.getType<_irrz92md.Expense?>()) {
      return (data != null ? _irrz92md.Expense.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_izw8z7ou.Greeting?>()) {
      return (data != null ? _izw8z7ou.Greeting.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i9ztykbt.Group?>()) {
      return (data != null ? _i9ztykbt.Group.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iz33r6vw.MemberProfile?>()) {
      return (data != null ? _iz33r6vw.MemberProfile.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ivv23faz.Settlement?>()) {
      return (data != null ? _ivv23faz.Settlement.fromJson(data) : null) as T;
    }
    if (t == List<String>) {
      return (data as List).map((e) => deserialize<String>(e)).toList() as T;
    }
    if (t == List<_im81wtrb.Expense>) {
      return (data as List)
              .map((e) => deserialize<_im81wtrb.Expense>(e))
              .toList()
          as T;
    }
    if (t == List<_iiyk2swh.MemberProfile>) {
      return (data as List)
              .map((e) => deserialize<_iiyk2swh.MemberProfile>(e))
              .toList()
          as T;
    }
    if (t == List<_ifaqmot9.Settlement>) {
      return (data as List)
              .map((e) => deserialize<_ifaqmot9.Settlement>(e))
              .toList()
          as T;
    }
    final modules = deserializationMetadata.modulesForDeserialization(
      t,
      className: rawDataClassName,
    );
    for (final module in modules) {
      try {
        return module.deserialize<T>(data, t);
      } on _isc.DeserializationTypeNotFoundException catch (_) {}
    }

    return super.deserialize<T>(data, t);
  }

  static String? getClassNameForType(Type type) {
    return switch (type) {
      _irrz92md.Expense => 'Expense',
      _izw8z7ou.Greeting => 'Greeting',
      _i9ztykbt.Group => 'Group',
      _iz33r6vw.MemberProfile => 'MemberProfile',
      _ivv23faz.Settlement => 'Settlement',
      _ => null,
    };
  }

  @override
  String? getClassNameForObject(Object? data) {
    String? className = super.getClassNameForObject(data);
    if (className != null) return className;

    if (data is Map<String, dynamic> && data['__className__'] is String) {
      return (data['__className__'] as String).replaceFirst('split_smart.', '');
    }

    switch (data) {
      case _irrz92md.Expense():
        return 'Expense';
      case _izw8z7ou.Greeting():
        return 'Greeting';
      case _i9ztykbt.Group():
        return 'Group';
      case _iz33r6vw.MemberProfile():
        return 'MemberProfile';
      case _ivv23faz.Settlement():
        return 'Settlement';
    }
    className = _iaic.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_idp.$className';
    }
    className = _iacc.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_core.$className';
    }
    return null;
  }

  @override
  dynamic deserializeByClassName(Map<String, dynamic> data) {
    var dataClassName = data['className'];
    if (dataClassName is! String) {
      return super.deserializeByClassName(data);
    }
    if (dataClassName == 'Expense') {
      return deserialize<_irrz92md.Expense>(data['data']);
    }
    if (dataClassName == 'Greeting') {
      return deserialize<_izw8z7ou.Greeting>(data['data']);
    }
    if (dataClassName == 'Group') {
      return deserialize<_i9ztykbt.Group>(data['data']);
    }
    if (dataClassName == 'MemberProfile') {
      return deserialize<_iz33r6vw.MemberProfile>(data['data']);
    }
    if (dataClassName == 'Settlement') {
      return deserialize<_ivv23faz.Settlement>(data['data']);
    }
    if (dataClassName.startsWith('serverpod_auth_idp.')) {
      return _iaic.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(19),
      });
    }
    if (dataClassName.startsWith('serverpod_auth_core.')) {
      return _iacc.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(20),
      });
    }
    return super.deserializeByClassName(data);
  }

  void _registerHostProtocols() {
    _iaic.Protocol().registerHostProtocol('split_smart', this);
    _iacc.Protocol().registerHostProtocol('split_smart', this);
  }

  @override
  String getModuleName() => 'split_smart';

  /// Maps any `Record`s known to this [Protocol] to their JSON representation
  ///
  /// Throws in case the record type is not known.
  ///
  /// This method will return `null` (only) for `null` inputs.
  Map<String, dynamic>? mapRecordToJson(Record? record) {
    if (record == null) {
      return null;
    }
    try {
      return _iaic.Protocol().mapRecordToJson(record);
    } catch (_) {}
    try {
      return _iacc.Protocol().mapRecordToJson(record);
    } catch (_) {}
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}
