// File generated from firebase config.
// ignore_for_file: type=lint
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        return web; // fallback
    }
  }

  // Your web app's Firebase configuration
const firebaseConfig = {
  apiKey: "AIzaSyCsUXVS75BPrKnxSguiZoGs0NIhPGY9WOo",
  authDomain: "planning-with-ai-513dc.firebaseapp.com",
  databaseURL: "https://planning-with-ai-513dc-default-rtdb.firebaseio.com",
  projectId: "planning-with-ai-513dc",
  storageBucket: "planning-with-ai-513dc.firebasestorage.app",
  messagingSenderId: "498049262142",
  appId: "1:498049262142:web:47164b6538522edc16e76f"
};

  // Для Android API-ключ и appId те же, если ты добавлял Android-приложение в Firebase.
  // Если нет — Android-сборка всё равно соберётся, но Firebase на Android работать не будет
  // до добавления Android-приложения в консоли Firebase.
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAVCTC7MymAiXxjGJ8oOVkYr35oqXqBy2g',
    appId: '1:320863683462:web:26036e437c8173096be207',
    messagingSenderId: '320863683462',
    projectId: 'clientindex-101a3',
    storageBucket: 'clientindex-101a3.firebasestorage.app',
  );
}
