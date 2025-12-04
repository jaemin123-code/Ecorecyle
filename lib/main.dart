import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'cert/cert_upload.dart';
import 'home/home_screen.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ★ 수정된 부분: try-catch로 감싸서 에러가 나도 무조건 앱을 켜도록 변경
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }
  } catch (e) {
    // 이미 초기화되었다는 에러가 나면 그냥 무시하고 넘어갑니다.
    print("⚠️ Firebase 초기화 경고(무시 가능): $e");
  }

  // ★ 로그인 시도
  try {
    if (FirebaseAuth.instance.currentUser == null) {
      await FirebaseAuth.instance.signInAnonymously();
      print("✅ 새롭게 익명 로그인 성공!");
    } else {
      print("✅ 이미 로그인 되어 있습니다. UID: ${FirebaseAuth.instance.currentUser?.uid}");
    }
  } catch (e) {
    print("⚠️ 로그인 과정 오류: $e");
  }

  // Firestore 설정
  FirebaseFirestore.instance.settings = const Settings(
    persistenceEnabled: false,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Eco Recycle App',
      theme: ThemeData(
        primarySwatch: Colors.green,
        useMaterial3: true,
      ),
      home: const HomeScreen(),
      routes: {
        '/certUpload': (context) => const CertUploadScreen(),
      },
    );
  }
}