import 'dart:convert';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

// Public client options from the House Rental Web Firebase registration.
const _webOptions = FirebaseOptions(
  apiKey: 'AIzaSyCHf6JfQ8fOnYkIbukxTsN8ixlyDAKFpBY',
  appId: '1:1049235337246:web:50faeb7015cfd767657e0f',
  messagingSenderId: '1049235337246',
  projectId: 'assignmentteam',
  authDomain: 'assignmentteam.firebaseapp.com',
  storageBucket: 'assignmentteam.firebasestorage.app',
);

Future<FirebaseApp> initializeAppFirebase() async {
  if (!kIsWeb) return Firebase.initializeApp();

  const localConfig = String.fromEnvironment('FIREBASE_WEB_CONFIG');
  if (localConfig.isEmpty) {
    return Firebase.initializeApp(options: _webOptions);
  }

  final config = jsonDecode(localConfig) as Map<String, dynamic>;
  String requiredValue(String key) {
    final value = config[key];
    if (value is! String || value.isEmpty) {
      throw StateError('Firebase Web configuration is missing $key.');
    }
    return value;
  }

  return Firebase.initializeApp(
    options: FirebaseOptions(
      apiKey: requiredValue('apiKey'),
      appId: requiredValue('appId'),
      messagingSenderId: requiredValue('messagingSenderId'),
      projectId: requiredValue('projectId'),
      authDomain: config['authDomain'] as String?,
      storageBucket: config['storageBucket'] as String?,
    ),
  );
}
