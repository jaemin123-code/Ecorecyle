import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart'; // ★ 핵심 추가: 내 아이디 찾기 위해 필요

// 기존에 만드신 위젯들 import (경로가 맞는지 확인해주세요)
import '../widgets/sprout_section.dart';
import '../widgets/tip_menu.dart';
import '../cert/cert_section.dart';
import 'quiz_section.dart';
import '../shop/shop_screen.dart';
import 'eco_participation.dart';
import '../cert/cert_upload.dart';

// 카메라 목록을 가져와서 AI 화면으로 이동
import 'package:camera/camera.dart'; // 상단에 import 추가
import '../camera/ai_camera_screen.dart'; // 파일 위치에 맞게 import

// ----------------------------------------------------------------------
// [수정됨] 실시간 포인트 표시 위젯
// ----------------------------------------------------------------------
class RealtimePointDisplay extends StatelessWidget {
  const RealtimePointDisplay({super.key});

  @override
  Widget build(BuildContext context) {
    // 1. 현재 로그인한 사용자 정보 가져오기
    final user = FirebaseAuth.instance.currentUser;

    // 로그인이 안 된 상태라면 0점으로 표시 (에러 방지)
    if (user == null) {
      return const Text("로그인 필요", style: TextStyle(color: Colors.white));
    }

    return StreamBuilder<DocumentSnapshot>(
      // 2. 'my_id'가 아니라 진짜 'user.uid'로 내 정보를 찾습니다.
      stream: FirebaseFirestore.instance.collection('users').doc(user.uid).snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Text("오류 발생", style: TextStyle(color: Colors.white));
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)
          );
        }

        if (!snapshot.hasData || !snapshot.data!.exists) {
          return const Text("💰 0 P", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white));
        }

        // 3. 데이터 가져오기
        final data = snapshot.data!.data() as Map<String, dynamic>;
        final points = data['point'] ?? 0; // DB에 'point' 필드가 없으면 0

        return Text(
          "💰 $points P",
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
        );
      },
    );
  }
}
// ----------------------------------------------------------------------

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // --------------------
      // 1. 드로어 (왼쪽 메뉴)
      // --------------------
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(color: Colors.green),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  const Text('환영합니다', style: TextStyle(color: Colors.white, fontSize: 18)),
                  // ★ 여기에 실시간 포인트 위젯 배치
                  const Padding(
                    padding: EdgeInsets.only(bottom: 8.0, top: 4.0),
                    child: RealtimePointDisplay(),
                  ),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.person),
              title: const Text('내 프로필'),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.star),
              title: const Text('포인트 상세'),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.store),
              title: const Text('상점'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ShopScreen()),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.support_agent),
              title: const Text('고객센터'),
              onTap: () => Navigator.pop(context),
            ),
          ],
        ),
      ),

      // --------------------
      // 2. 앱 바 & 바디
      // --------------------
      appBar: AppBar(
        title: const Text('EcoRecycle', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.green,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: const [
          // (선택사항) 앱바 오른쪽 상단에도 포인트를 보여주고 싶다면 아래 주석을 해제하세요.
          // Center(child: Padding(padding: EdgeInsets.only(right: 16), child: RealtimePointDisplay())),
        ],
      ),
      body: const SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 10, vertical: 10), // 여백 살짝 조정
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SproutSection(),
              SizedBox(height: 16),
              TipMenu(),
              SizedBox(height: 16),
              EcoParticipationSection(),
              SizedBox(height: 16),
              CertSection(),
              SizedBox(height: 16),
              QuizSection(),
              SizedBox(height: 80), // 하단 버튼에 가려지지 않게 여유 공간
            ],
          ),
        ),
      ),

      // --------------------
      // 3. 바텀 네비게이션 바
      // --------------------
      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),
        notchMargin: 6.0,
        child: SizedBox(
          height: 60,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              IconButton(
                  icon: const Icon(Icons.home),
                  color: Colors.green,
                  onPressed: () {},
                  iconSize: 28
              ),

              // ★★★ 여기를 수정했습니다! (중앙 카메라 버튼) ★★★
              ElevatedButton(
                onPressed: () async {
                  // 1. 사용 가능한 카메라 목록 가져오기
                  final cameras = await availableCameras();

                  // 2. AI 카메라 화면으로 이동
                  if (context.mounted) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => AiCameraScreen(cameras: cameras),
                      ),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  shape: const CircleBorder(),
                  backgroundColor: Colors.green,
                  padding: const EdgeInsets.all(14),
                  elevation: 4,
                ),
                child: const Icon(Icons.camera_alt, size: 28, color: Colors.white),
              ),
              // ★★★ 수정 끝 ★★★

              IconButton(
                  icon: const Icon(Icons.person),
                  color: Colors.grey,
                  onPressed: () {},
                  iconSize: 28
              ),
            ],
          ),
        ),
      ),
    );
  }
}