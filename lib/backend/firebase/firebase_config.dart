import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

Future initFirebase() async {
  if (kIsWeb) {
    await Firebase.initializeApp(
        options: FirebaseOptions(
            apiKey: "AIzaSyBAaOkg5fCT-g1sxHmgYa3Za-M7kVojhdY",
            authDomain: "furbanit-bjohhe.firebaseapp.com",
            projectId: "furbanit-bjohhe",
            storageBucket: "furbanit-bjohhe.appspot.com",
            messagingSenderId: "483067798400",
            appId: "1:483067798400:web:7e06bd6b8c49b9d6941765"));
  } else {
    await Firebase.initializeApp();
  }
}
