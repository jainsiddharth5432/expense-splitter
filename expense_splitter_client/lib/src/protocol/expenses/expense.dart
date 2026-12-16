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

abstract class Expense
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  Expense._({
    this.id,
    required this.groupId,
    required this.title,
    required this.amountPaise,
    required this.paidBy,
    required this.splitBetween,
  });

  factory Expense({
    int? id,
    required int groupId,
    required String title,
    required int amountPaise,
    required String paidBy,
    required List<String> splitBetween,
  }) = _ExpenseImpl;

  factory Expense.fromJson(Map<String, dynamic> jsonSerialization) {
    return Expense(
      id: jsonSerialization['id'] as int?,
      groupId: jsonSerialization['groupId'] as int,
      title: jsonSerialization['title'] as String,
      amountPaise: jsonSerialization['amountPaise'] as int,
      paidBy: jsonSerialization['paidBy'] as String,
      splitBetween: _i4fsxfe3.Protocol().deserialize<List<String>>(
        jsonSerialization['splitBetween'],
      ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  int groupId;

  String title;

  /// Amount in paise, to avoid decimal rounding errors.
  int amountPaise;

  String paidBy;

  List<String> splitBetween;

  /// Returns a shallow copy of this [Expense]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  Expense copyWith({
    int? id,
    int? groupId,
    String? title,
    int? amountPaise,
    String? paidBy,
    List<String>? splitBetween,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Expense',
      if (id != null) 'id': id,
      'groupId': groupId,
      'title': title,
      'amountPaise': amountPaise,
      'paidBy': paidBy,
      'splitBetween': splitBetween.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Expense',
      if (id != null) 'id': id,
      'groupId': groupId,
      'title': title,
      'amountPaise': amountPaise,
      'paidBy': paidBy,
      'splitBetween': splitBetween.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ExpenseImpl extends Expense {
  _ExpenseImpl({
    int? id,
    required int groupId,
    required String title,
    required int amountPaise,
    required String paidBy,
    required List<String> splitBetween,
  }) : super._(
         id: id,
         groupId: groupId,
         title: title,
         amountPaise: amountPaise,
         paidBy: paidBy,
         splitBetween: splitBetween,
       );

  /// Returns a shallow copy of this [Expense]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  Expense copyWith({
    Object? id = _Undefined,
    int? groupId,
    String? title,
    int? amountPaise,
    String? paidBy,
    List<String>? splitBetween,
  }) {
    return Expense(
      id: id is int? ? id : this.id,
      groupId: groupId ?? this.groupId,
      title: title ?? this.title,
      amountPaise: amountPaise ?? this.amountPaise,
      paidBy: paidBy ?? this.paidBy,
      splitBetween: splitBetween ?? this.splitBetween.map((e0) => e0).toList(),
    );
  }
}
