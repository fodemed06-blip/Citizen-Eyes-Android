// Automatic FlutterFlow imports
import '/backend/backend.dart';
import '/backend/schema/structs/index.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import 'index.dart'; // Imports other custom actions
import '/flutter_flow/custom_functions.dart'; // Imports custom functions
import 'package:flutter/material.dart';
// Begin custom action code
// DO NOT REMOVE OR MODIFY THE CODE ABOVE!

import 'package:cloud_firestore/cloud_firestore.dart';

Future<void> recalculateUserRanking() async {
  final firestore = FirebaseFirestore.instance;

  // 1️⃣ Récupérer tous les users
  final querySnapshot = await firestore.collection('users').get();

  // 2️⃣ Filtrer uniquement ceux qui ont un champ "points" valide
  final validUsers = querySnapshot.docs.where((doc) {
    final data = doc.data();
    if (!data.containsKey('points')) return false;

    final points = data['points'];
    return points is int || points is double;
  }).toList();

  // 3️⃣ Trier par points décroissants
  validUsers.sort((a, b) {
    final num pointsA = a['points'];
    final num pointsB = b['points'];
    return pointsB.compareTo(pointsA); // décroissant
  });

  // 4️⃣ Mettre à jour le rank
  int rank = 1;
  for (final doc in validUsers) {
    await doc.reference.update({
      'rank': rank,
    });
    rank++;
  }
}

// Set your action name, define your arguments and return parameter,
// and then add the boilerplate code using the green button on the right!
