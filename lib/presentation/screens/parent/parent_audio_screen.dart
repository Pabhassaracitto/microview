import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:just_audio/just_audio.dart';
import 'package:microview/core/database/hive_setup.dart';
import 'package:microview/data/models/bit.dart';
import 'package:microview/domain/parent_audio_service.dart';

class ParentAudioScreen extends StatefulWidget {
  const ParentAudioScreen({super.key});

  @override
  State<ParentAudioScreen> createState() => _ParentAudioScreenState();
}

class _ParentAudioScreenState extends State<ParentAudioScreen> {
  final _service = ParentAudioService();
  final _player = AudioPlayer();
  String _query = '';
  String? _recordingId;
  bool _busy = false;

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Không thể thực hiện. Hãy kiểm tra quyền microphone và thử lại.'),
        ));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  void dispose() {
    _service.dispose();
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bits = Hive.box<Bit>(HiveSetup.bitsBox).values
        .where((bit) => bit.nameVi.toLowerCase().contains(_query.toLowerCase()))
        .toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Giọng nói của cha mẹ')),
      body: !_service.supported
          ? const Center(child: Text('Ghi âm chưa được hỗ trợ trên web.'))
          : Column(children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: TextField(
                  decoration: const InputDecoration(labelText: 'Tìm Bit theo tên', prefixIcon: Icon(Icons.search)),
                  onChanged: (value) => setState(() => _query = value),
                ),
              ),
              const Text('Mỗi bản ghi tối đa 15 giây.'),
              Expanded(child: ListView.builder(
                itemCount: bits.length,
                itemBuilder: (context, index) {
                  final bit = bits[index];
                  final recording = _recordingId == bit.id;
                  return ListTile(
                    title: Text(bit.nameVi),
                    trailing: Wrap(children: [
                      IconButton(
                        tooltip: recording ? 'Dừng ghi' : 'Ghi âm',
                        icon: Icon(recording ? Icons.stop : Icons.mic),
                        onPressed: _busy || (_recordingId != null && !recording) ? null : () => _run(() async {
                          if (recording) {
                            try { await _service.stop(); } finally { _recordingId = null; }
                          } else {
                            await _player.stop();
                            await _service.start(bit.id, onLimit: () {
                              if (mounted) setState(() => _recordingId = null);
                            });
                            _recordingId = bit.id;
                          }
                        }),
                      ),
                      IconButton(
                        tooltip: 'Phát bản ghi', icon: const Icon(Icons.play_arrow),
                        onPressed: _busy || _recordingId != null ? null : () => _run(() async {
                          final path = await _service.pathFor(bit.id);
                          if (path == null) throw StateError('Chưa có bản ghi');
                          await _player.setFilePath(path);
                          // Playback continues without blocking other controls.
                          _player.play();
                        }),
                      ),
                      IconButton(
                        tooltip: 'Xóa bản ghi', icon: const Icon(Icons.delete_outline),
                        onPressed: _busy || _recordingId != null ? null : () => _run(() async {
                          await _player.stop();
                          await _service.delete(bit.id);
                        }),
                      ),
                    ]),
                  );
                },
              )),
            ]),
    );
  }
}
