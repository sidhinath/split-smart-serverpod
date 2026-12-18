/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:serverpod_client/serverpod_client.dart' as _isc;

abstract class MemberProfile
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  MemberProfile._({
    this.id,
    required this.groupId,
    this.upiId,
  });

  factory MemberProfile({
    int? id,
    required int groupId,
    String? upiId,
  }) = _MemberProfileImpl;

  factory MemberProfile.fromJson(Map<String, dynamic> jsonSerialization) {
    return MemberProfile(
      id: jsonSerialization['id'] as int?,
      groupId: jsonSerialization['groupId'] as int,
      upiId: jsonSerialization['upiId'] as String?,
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  int groupId;

  String? upiId;

  /// Returns a shallow copy of this [MemberProfile]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  MemberProfile copyWith({
    int? id,
    int? groupId,
    String? upiId,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'MemberProfile',
      if (id != null) 'id': id,
      'groupId': groupId,
      if (upiId != null) 'upiId': upiId,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'MemberProfile',
      if (id != null) 'id': id,
      'groupId': groupId,
      if (upiId != null) 'upiId': upiId,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _MemberProfileImpl extends MemberProfile {
  _MemberProfileImpl({
    int? id,
    required int groupId,
    String? upiId,
  }) : super._(
         id: id,
         groupId: groupId,
         upiId: upiId,
       );

  /// Returns a shallow copy of this [MemberProfile]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  MemberProfile copyWith({
    Object? id = _Undefined,
    int? groupId,
    Object? upiId = _Undefined,
  }) {
    return MemberProfile(
      id: id is int? ? id : this.id,
      groupId: groupId ?? this.groupId,
      upiId: upiId is String? ? upiId : this.upiId,
    );
  }
}
