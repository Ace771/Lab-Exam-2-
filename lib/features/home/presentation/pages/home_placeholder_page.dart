import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/widgets/app_empty_state.dart';

class HomePlaceholderPage extends StatelessWidget {
  const HomePlaceholderPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppConstants.appName),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  Color(0xFF4F46E5),
                  Color(0xFF6366F1),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(AppConstants.cardRadius),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x224F46E5),
                  blurRadius: 18,
                  offset: Offset(0, 8),
                ),
              ],
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.badge_outlined,
                  size: 44,
                  color: Colors.white,
                ),
                SizedBox(height: 12),
                Text(
                  'HRIS Smart Assistant',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'แอป HR แบบ Offline-First พร้อม AI Assistant สำหรับการลา การลงเวลา และการจัดการงาน',
                  style: TextStyle(
                    fontSize: 15,
                    height: 1.5,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Row(
                    children: [
                      _MenuCard(
                        icon: Icons.access_time_outlined,
                        title: 'Attendance',
                        subtitle: 'เช็กอิน / เช็กเอาต์',
                      ),
                      const SizedBox(width: 12),
                      _MenuCard(
                        icon: Icons.event_note_outlined,
                        title: 'Leave',
                        subtitle: 'ระบบจัดการการลา',
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _MenuCard(
                        icon: Icons.assignment_outlined,
                        title: 'Tasks',
                        subtitle: 'งานที่ได้รับมอบหมาย',
                      ),
                      const SizedBox(width: 12),
                      _MenuCard(
                        icon: Icons.smart_toy_outlined,
                        title: 'AI Assistant',
                        subtitle: 'สรุปข้อความอัตโนมัติ',
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          const SizedBox(
            height: 250,
            child: AppEmptyState(
              icon: Icons.rocket_launch_outlined,
              title: 'เริ่มต้นโครงสร้างโปรเจกต์สำเร็จ',
              subtitle:
                  'ขั้นตอนถัดไปคือทำ App Shell, Routing, Login, Home Dashboard และฟีเจอร์ Leave',
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _MenuCard({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        height: 120,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: const Color(0xFFE5E7EB),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: Colors.indigo),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.black54,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}