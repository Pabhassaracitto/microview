import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text('MicroView', style: TextStyle(color: Color(0xFF333333), fontWeight: FontWeight.bold)),
        actions: [
          IconButton(onPressed: () {}, icon: const Icon(Icons.account_circle, color: Color(0xFF4CAF50))),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildChildHeader(),
            const SizedBox(height: 20),
            _buildQuickStartButton(context),
            const SizedBox(height: 20),
            _buildCategoryList(),
          ],
        ),
      ),
    );
  }

  Widget _buildChildHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: const Color(0xFF4CAF50).withOpacity(0.1), borderRadius: BorderRadius.circular(16)),
      child: const Row(
        children: [
          CircleAvatar(radius: 25, child: Text('👧', style: TextStyle(fontSize: 24))),
          SizedBox(width: 12),
          Column(crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Minh Anh', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              Text('2t 6th • 487 Bits đã học', style: TextStyle(fontSize: 12, color: Colors.grey)),
            ],
          ),
          Spacer(),
          Text('🔥 12 ngày', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.orange)),
        ],
      ),
    );
  }

  Widget _buildQuickStartButton(BuildContext context) {
    return SizedBox(width: double.infinity, height: 60,
      child: ElevatedButton.icon(
        onPressed: () => Navigator.pushNamed(context, '/session'),
        icon: const Icon(Icons.play_arrow, size: 30),
        label: const Text('BẮT ĐẦU NGAY', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF4CAF50), foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
      ),
    );
  }

  Widget _buildCategoryList() {
    return Column(crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Danh sách đang học', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        _buildCategoryCard('🦋 Côn trùng', 18, 30),
        _buildCategoryCard('🎨 Van Gogh', 28, 30),
      ],
    );
  }

  Widget _buildCategoryCard(String title, int current, int max) {
    return Card(elevation: 0, margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(title: Text(title), subtitle: LinearProgressIndicator(value: current/max, backgroundColor: Colors.grey[200], color: const Color(0xFF4CAF50)), trailing: Text('$current/$max')),
    );
  }
}
