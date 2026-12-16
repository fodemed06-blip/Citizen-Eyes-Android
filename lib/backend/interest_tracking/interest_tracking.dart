import 'package:cloud_firestore/cloud_firestore.dart';

import '/auth/firebase_auth/auth_util.dart';

Future<void> logInterest({
  required String theme,
  required String source,
  required String label,
}) async {
  final userRef = currentUserReference;
  if (userRef == null || theme.trim().isEmpty) return;
  try {
    await userRef.collection('interest_events').add({
      'theme': theme,
      'source': source,
      'label': label,
      'created_at': FieldValue.serverTimestamp(),
    });
  } catch (_) {}
}
