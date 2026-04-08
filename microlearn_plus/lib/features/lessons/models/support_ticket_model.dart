import 'package:cloud_firestore/cloud_firestore.dart';

class SupportTicketModel {
  final String id;
  final String uid;
  final String email;
  final String type;
  final String subject;
  final String message;
  final String status;
  final DateTime? createdAt;

  SupportTicketModel({
    required this.id,
    required this.uid,
    required this.email,
    required this.type,
    required this.subject,
    required this.message,
    required this.status,
    required this.createdAt,
  });

  factory SupportTicketModel.fromMap(String id, Map<String, dynamic> map) {
    return SupportTicketModel(
      id: id,
      uid: (map['uid'] ?? '').toString(),
      email: (map['email'] ?? '').toString(),
      type: (map['type'] ?? '').toString(),
      subject: (map['subject'] ?? '').toString(),
      message: (map['message'] ?? '').toString(),
      status: (map['status'] ?? 'open').toString(),
      createdAt: map['createdAt'] is Timestamp
          ? (map['createdAt'] as Timestamp).toDate()
          : null,
    );
  }
}
