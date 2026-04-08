import 'package:cloud_firestore/cloud_firestore.dart';

import '../features/lessons/models/support_ticket_model.dart';

class SupportTicketService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _tickets =>
      _firestore.collection('support_tickets');

  Stream<List<SupportTicketModel>> streamAllTickets() {
    return _tickets.snapshots().map((snapshot) {
      final tickets = snapshot.docs
          .map((doc) => SupportTicketModel.fromMap(doc.id, doc.data()))
          .toList();

      tickets.sort((a, b) {
        final aDate = a.createdAt;
        final bDate = b.createdAt;

        if (aDate == null && bDate == null) return 0;
        if (aDate == null) return 1;
        if (bDate == null) return -1;

        return bDate.compareTo(aDate);
      });

      return tickets;
    });
  }

  Future<void> updateTicketStatus({
    required String ticketId,
    required String status,
  }) async {
    await _tickets.doc(ticketId).update({'status': status});
  }
}
