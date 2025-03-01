import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/services.dart';

import '../firebase_options.dart';

class GlobalInitialization {
  static Future<void> initGlobalConfig()async{
    await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform
    );
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  }
}