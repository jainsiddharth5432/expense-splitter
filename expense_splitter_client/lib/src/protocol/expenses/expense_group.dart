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
import 'package:expense_splitter_client/src/protocol/protocol.dart'
    as _i4fsxfe3;
import 'package:serverpod_client/serverpod_client.dart' as _isc;

abstract class ExpenseGroup
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  ExpenseGroup._({
    this.id,
    required this.name,
    required this.members,
  });

  factory ExpenseGroup({
    int? id,
    required String name,
    required List<String> members,
  }) = _ExpenseGroupImpl;

  factory ExpenseGroup.fromJson(Map<String, dynamic> jsonSerialization) {
    return ExpenseGroup(
      id: jsonSerialization['id'] as int?,
      name: jsonSerialization['name'] as String,
      members: _i4fsxfe3.Protocol().deserialize<List<String>>(
        jsonSerialization['members'],
      ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  String name;

  List<String> members;

  /// Returns a shallow copy of this [ExpenseGroup]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  ExpenseGroup copyWith({
    int? id,
    String? name,
    List<String>? members,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ExpenseGroup',
      if (id != null) 'id': id,
      'name': name,
      'members': members.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ExpenseGroup',
      if (id != null) 'id': id,
      'name': name,
      'members': members.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ExpenseGroupImpl extends ExpenseGroup {
  _ExpenseGroupImpl({
    int? id,
    required String name,
    required List<String> members,
  }) : super._(
         id: id,
         name: name,
         members: members,
       );

  /// Returns a shallow copy of this [ExpenseGroup]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  ExpenseGroup copyWith({
    Object? id = _Undefined,
    String? name,
    List<String>? members,
  }) {
    return ExpenseGroup(
      id: id is int? ? id : this.id,
      name: name ?? this.name,
      members: members ?? this.members.map((e0) => e0).toList(),
    );
  }
}
