import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: ProfileDashboardScreen(),
    );
  }
}

class ProfileDashboardScreen extends StatefulWidget {
  const ProfileDashboardScreen({super.key});

  @override
  State<ProfileDashboardScreen> createState() => _ProfileDashboardScreenState();
}

class _ProfileDashboardScreenState extends State<ProfileDashboardScreen> {
  // 학습 목표 데이터 리스트
  final List<Map<String, dynamic>> _goals = [
    {'title': '4주차 위젯 조합 레이아웃 완성', 'isDone': true},
    {'title': 'flutter analyze 명령으로 정적 분석 통과', 'isDone': false},
    {'title': 'README.md 작성 및 캡처본 첨부', 'isDone': false},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('프로필 & 목표 대시보드'),
        backgroundColor: Colors.blueAccent,
      ),
      body: Column(
        children: [
          // 1. 프로필 요약 카드 영역 (Row + Column + Text + Icon 조합)
          Container(
            padding: const EdgeInsets.all(16.0),
            color: Colors.blue.shade50,
            child: Row(
              children: [
                const Icon(
                  Icons.account_circle,
                  size: 60,
                  color: Colors.blue,
                ),
                const SizedBox(width: 16),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '홍길동 (2023136068)',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text('Flutter 모바일 앱 개발 수강생'),
                  ],
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          // 2. 목표 목록 영역 (ListView + ListTile + IconButton 조합)
          Expanded(
            child: ListView.builder(
              itemCount: _goals.length,
              itemBuilder: (context, index) {
                final item = _goals[index];
                final isDone = item['isDone'] as bool;

                return ListTile(
                  leading: Icon(
                    isDone ? Icons.check_circle : Icons.radio_button_unchecked,
                    color: isDone ? Colors.green : Colors.grey,
                  ),
                  title: Text(
                    item['title'] as String,
                    style: TextStyle(
                      decoration: isDone ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  trailing: ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _goals[index]['isDone'] = !isDone;
                      });
                    },
                    child: Text(isDone ? '취소' : '완료'),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}