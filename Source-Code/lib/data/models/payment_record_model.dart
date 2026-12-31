import '../../domain/entities/payment_record.dart';

/// JSON-serializable data model mapping between storage and [PaymentRecord].
class PaymentRecordModel {
  const PaymentRecordModel({
    required this.id,
    required this.groupId,
    required this.groupName,
    required this.memberName,
    required this.amountDue,
    required this.amountPaid,
    required this.status,
    this.paidAtIso,
    this.paymentMethod,
    this.note = '',
  });

  factory PaymentRecordModel.fromEntity(PaymentRecord entity) {
    return PaymentRecordModel(
      id: entity.id,
      groupId: entity.groupId,
      groupName: entity.groupName,
      memberName: entity.memberName,
      amountDue: entity.amountDue,
      amountPaid: entity.amountPaid,
      status: entity.status.name,
      paidAtIso: entity.paidAt?.toIso8601String(),
      paymentMethod: entity.paymentMethod,
      note: entity.note,
    );
  }

  factory PaymentRecordModel.fromJson(Map<String, dynamic> json) {
    return PaymentRecordModel(
      id: json['id']?.toString() ?? '',
      groupId: json['groupId']?.toString() ?? '',
      groupName: json['groupName']?.toString() ?? 'General',
      memberName: json['memberName']?.toString() ?? '',
      amountDue: (json['amountDue'] as num?)?.toDouble() ?? 0.0,
      amountPaid: (json['amountPaid'] as num?)?.toDouble() ?? 0.0,
      status: json['status']?.toString() ?? PaymentStatus.unpaid.name,
      paidAtIso: json['paidAt']?.toString(),
      paymentMethod: json['paymentMethod']?.toString(),
      note: json['note']?.toString() ?? '',
    );
  }

  final String id;
  final String groupId;
  final String groupName;
  final String memberName;
  final double amountDue;
  final double amountPaid;
  final String status;
  final String? paidAtIso;
  final String? paymentMethod;
  final String note;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'groupId': groupId,
      'groupName': groupName,
      'memberName': memberName,
      'amountDue': amountDue,
      'amountPaid': amountPaid,
      'status': status,
      if (paidAtIso != null) 'paidAt': paidAtIso,
      if (paymentMethod != null) 'paymentMethod': paymentMethod,
      'note': note,
    };
  }

  PaymentRecord toEntity() {
    final parsedStatus = PaymentStatus.values.firstWhere(
      (s) => s.name == status,
      orElse: () => PaymentStatus.unpaid,
    );
    return PaymentRecord(
      id: id,
      groupId: groupId,
      groupName: groupName,
      memberName: memberName,
      amountDue: amountDue,
      amountPaid: amountPaid,
      status: parsedStatus,
      paidAt: paidAtIso != null ? DateTime.tryParse(paidAtIso!) : null,
      paymentMethod: paymentMethod,
      note: note,
    );
  }
}
