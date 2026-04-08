import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_texts.dart';
import '../../core/app_theme_helper.dart';
import '../../core/settings_manager.dart';

class ReportProblemScreen extends StatefulWidget {
  const ReportProblemScreen({super.key});

  @override
  State<ReportProblemScreen> createState() => _ReportProblemScreenState();
}

class _ReportProblemScreenState extends State<ReportProblemScreen> {
  final TextEditingController _subjectController = TextEditingController();
  final TextEditingController _messageController = TextEditingController();

  String _selectedType = 'Bug';
  bool _isSending = false;

  @override
  void dispose() {
    _subjectController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _submitReport() async {
    final texts = AppTexts(context.read<SettingsManager>().language);
    final user = FirebaseAuth.instance.currentUser;
    print('UID: ${user?.uid}');
    print('EMAIL: ${user?.email}');
    print('IS NULL?: ${user == null}');

    final subject = _subjectController.text.trim();
    final message = _messageController.text.trim();

    if (subject.isEmpty || message.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            texts.isEnglish
                ? 'Complete all fields'
                : 'Completa todos los campos',
          ),
        ),
      );
      return;
    }

    setState(() {
      _isSending = true;
    });

    try {
      await FirebaseFirestore.instance.collection('support_tickets').add({
        'uid': user?.uid ?? '',
        'email': user?.email ?? '',
        'type': _selectedType,
        'subject': subject,
        'message': message,
        'status': 'open',
        'createdAt': FieldValue.serverTimestamp(),
      });

      _subjectController.clear();
      _messageController.clear();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            texts.isEnglish
                ? 'Report sent successfully'
                : 'Reporte enviado correctamente',
          ),
        ),
      );
    } catch (e) {
      print('ERROR REPORTE: $e');
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            texts.isEnglish
                ? 'Could not send report: $e'
                : 'No se pudo enviar el reporte: $e',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSending = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppTexts(context.watch<SettingsManager>().language);

    final bgColor = AppThemeHelper.scaffoldBg(context);
    final cardColor = AppThemeHelper.cardBg(context);
    final inputBg = AppThemeHelper.inputBg(context);
    final textPrimary = AppThemeHelper.textPrimary(context);
    final textSecondary = AppThemeHelper.textSecondary(context);

    final typeOptions = ['Bug', 'UI', 'Performance', 'Other'];

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        title: Text(
          texts.isEnglish ? 'Report a problem' : 'Reportar un problema',
          style: TextStyle(color: textPrimary, fontWeight: FontWeight.bold),
        ),
        iconTheme: IconThemeData(color: textPrimary),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                texts.isEnglish
                    ? 'Tell us what happened'
                    : 'Cuéntanos qué pasó',
                style: TextStyle(
                  color: textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                texts.isEnglish
                    ? 'Your report will help us improve the app'
                    : 'Tu reporte nos ayudará a mejorar la aplicación',
                style: TextStyle(color: textSecondary),
              ),
              const SizedBox(height: 18),
              DropdownButtonFormField<String>(
                value: _selectedType,
                dropdownColor: cardColor,
                style: TextStyle(color: textPrimary),
                decoration: InputDecoration(
                  labelText: texts.isEnglish
                      ? 'Problem type'
                      : 'Tipo de problema',
                  labelStyle: TextStyle(color: textSecondary),
                  filled: true,
                  fillColor: inputBg,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
                items: typeOptions.map((type) {
                  return DropdownMenuItem(
                    value: type,
                    child: Text(
                      texts.isEnglish
                          ? type
                          : type == 'Bug'
                          ? 'Error'
                          : type == 'UI'
                          ? 'Interfaz'
                          : type == 'Performance'
                          ? 'Rendimiento'
                          : 'Otro',
                    ),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value == null) return;
                  setState(() {
                    _selectedType = value;
                  });
                },
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _subjectController,
                style: TextStyle(color: textPrimary),
                decoration: InputDecoration(
                  labelText: texts.isEnglish ? 'Subject' : 'Asunto',
                  labelStyle: TextStyle(color: textSecondary),
                  filled: true,
                  fillColor: inputBg,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _messageController,
                minLines: 5,
                maxLines: 8,
                style: TextStyle(color: textPrimary),
                decoration: InputDecoration(
                  labelText: texts.isEnglish ? 'Description' : 'Descripción',
                  labelStyle: TextStyle(color: textSecondary),
                  alignLabelWithHint: true,
                  filled: true,
                  fillColor: inputBg,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isSending ? null : _submitReport,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppThemeHelper.accent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: _isSending
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.4,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        )
                      : Text(
                          texts.isEnglish ? 'Send report' : 'Enviar reporte',
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
