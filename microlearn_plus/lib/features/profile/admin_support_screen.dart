import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_texts.dart';
import '../../core/app_theme_helper.dart';
import '../../core/settings_manager.dart';

class AdminSupportScreen extends StatelessWidget {
  const AdminSupportScreen({super.key});

  Future<void> _updateTicketStatus({
    required BuildContext context,
    required String ticketId,
    required String status,
  }) async {
    final texts = AppTexts(context.read<SettingsManager>().language);

    try {
      await FirebaseFirestore.instance
          .collection('support_tickets')
          .doc(ticketId)
          .update({'status': status});

      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            texts.isEnglish ? 'Ticket updated' : 'Reporte actualizado',
          ),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            texts.isEnglish
                ? 'Could not update ticket: $e'
                : 'No se pudo actualizar el reporte: $e',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppTexts(context.watch<SettingsManager>().language);

    final bgColor = AppThemeHelper.scaffoldBg(context);
    final textPrimary = AppThemeHelper.textPrimary(context);
    final textSecondary = AppThemeHelper.textSecondary(context);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        title: Text(
          texts.isEnglish ? 'Support admin panel' : 'Panel de administración',
          style: TextStyle(color: textPrimary, fontWeight: FontWeight.bold),
        ),
        iconTheme: IconThemeData(color: textPrimary),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('support_tickets')
            .snapshots(),
        builder: (context, snapshot) {
          final isFirstLoad =
              snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData;

          if (isFirstLoad) {
            return Center(
              child: CircularProgressIndicator(color: AppThemeHelper.accent),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  'Error: ${snapshot.error}',
                  style: TextStyle(color: textSecondary),
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          final docs = [...(snapshot.data?.docs ?? [])];

          docs.sort((a, b) {
            final aCreatedAt = a.data()['createdAt'];
            final bCreatedAt = b.data()['createdAt'];

            if (aCreatedAt is Timestamp && bCreatedAt is Timestamp) {
              return bCreatedAt.compareTo(aCreatedAt);
            }
            if (aCreatedAt is Timestamp) return -1;
            if (bCreatedAt is Timestamp) return 1;
            return 0;
          });

          if (docs.isEmpty) {
            return Center(
              child: Text(
                texts.isEnglish
                    ? 'No support tickets yet'
                    : 'Aún no hay reportes',
                style: TextStyle(color: textSecondary),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
            itemCount: docs.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final doc = docs[index];
              final data = doc.data();

              final subject = (data['subject'] ?? '').toString().trim();
              final type = (data['type'] ?? '').toString().trim();
              final email = (data['email'] ?? '').toString().trim();
              final uid = (data['uid'] ?? '').toString().trim();
              final message = (data['message'] ?? '').toString().trim();
              final status = (data['status'] ?? 'open').toString().trim();

              return _TicketCard(
                ticketId: doc.id,
                subject: subject.isEmpty
                    ? (texts.isEnglish ? 'No subject' : 'Sin asunto')
                    : subject,
                type: type,
                email: email,
                uid: uid,
                message: message.isEmpty
                    ? (texts.isEnglish ? 'No message' : 'Sin mensaje')
                    : message,
                status: status,
                onUpdateStatus: (newStatus) {
                  _updateTicketStatus(
                    context: context,
                    ticketId: doc.id,
                    status: newStatus,
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}

class _TicketCard extends StatelessWidget {
  final String ticketId;
  final String subject;
  final String type;
  final String email;
  final String uid;
  final String message;
  final String status;
  final ValueChanged<String> onUpdateStatus;

  const _TicketCard({
    required this.ticketId,
    required this.subject,
    required this.type,
    required this.email,
    required this.uid,
    required this.message,
    required this.status,
    required this.onUpdateStatus,
  });

  Color _statusColor(String status) {
    switch (status) {
      case 'open':
        return Colors.orange;
      case 'in_progress':
        return Colors.blue;
      case 'closed':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'open':
        return 'Open';
      case 'in_progress':
        return 'In Progress';
      case 'closed':
        return 'Closed';
      default:
        return status;
    }
  }

  @override
  Widget build(BuildContext context) {
    final cardColor = AppThemeHelper.cardBg(context);
    final textPrimary = AppThemeHelper.textPrimary(context);
    final textSecondary = AppThemeHelper.textSecondary(context);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            runSpacing: 8,
            spacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                subject,
                style: TextStyle(
                  color: textPrimary,
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: _statusColor(status).withOpacity(0.16),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  _statusLabel(status),
                  style: TextStyle(
                    color: _statusColor(status),
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'Type: ${type.isEmpty ? '-' : type}',
            style: TextStyle(color: textSecondary),
          ),
          const SizedBox(height: 4),
          Text(
            'Email: ${email.isEmpty ? '-' : email}',
            style: TextStyle(color: textSecondary),
          ),
          const SizedBox(height: 4),
          Text(
            'UID: ${uid.isEmpty ? '-' : uid}',
            style: TextStyle(color: textSecondary, fontSize: 12),
          ),
          const SizedBox(height: 12),
          Text(message, style: TextStyle(color: textPrimary, height: 1.4)),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => onUpdateStatus('open'),
                  child: const Text('Open'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton(
                  onPressed: () => onUpdateStatus('in_progress'),
                  child: const Text('In Progress'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton(
                  onPressed: () => onUpdateStatus('closed'),
                  child: const Text('Closed'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
