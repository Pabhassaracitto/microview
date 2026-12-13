import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:microview/core/providers/repository_providers.dart';
import 'package:microview/domain/custom_bit_service.dart';
import 'package:microview/presentation/screens/home/home_provider.dart';

class CustomBitScreen extends ConsumerStatefulWidget {
  /// Allows the gallery to be replaced in widget tests.
  final Future<Uint8List?> Function()? pickImage;
  const CustomBitScreen({super.key, this.pickImage});

  @override
  ConsumerState<CustomBitScreen> createState() => _CustomBitScreenState();
}

class _CustomBitScreenState extends ConsumerState<CustomBitScreen> {
  final _nameVi = TextEditingController();
  final _nameEn = TextEditingController();
  final _facts = List.generate(3, (_) => TextEditingController());
  Uint8List? _bytes;
  ui.Image? _image;
  bool _crop = false;
  bool _approved = false;
  bool _busy = false;
  Offset _position = const Offset(.5, .5);
  String? _error;

  @override
  void dispose() {
    _nameVi.dispose();
    _nameEn.dispose();
    for (final fact in _facts) { fact.dispose(); }
    _image?.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    try {
      final bytes = widget.pickImage != null
          ? await widget.pickImage!()
          : await (await ImagePicker().pickImage(source: ImageSource.gallery))?.readAsBytes();
      if (bytes == null) return;
      final codec = await ui.instantiateImageCodec(bytes);
      final image = (await codec.getNextFrame()).image;
      codec.dispose();
      if (!mounted) { image.dispose(); return; }
      setState(() {
        _image?.dispose();
        _image = image;
        _bytes = bytes;
        _position = const Offset(.5, .5);
        _approved = false;
        _error = null;
      });
    } catch (_) {
      if (mounted) setState(() => _error = 'Không thể mở ảnh. Hãy thử lại.');
    }
  }

  Future<Uint8List> _croppedBytes() async {
    final image = _image!;
    final side = image.width < image.height ? image.width : image.height;
    final left = (image.width - side) * _position.dx;
    final top = (image.height - side) * _position.dy;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    canvas.drawImageRect(image, Rect.fromLTWH(left, top, side.toDouble(), side.toDouble()),
        Rect.fromLTWH(0, 0, side.toDouble(), side.toDouble()), Paint());
    final picture = recorder.endRecording();
    final cropped = await picture.toImage(side, side);
    picture.dispose();
    try {
      final data = await cropped.toByteData(format: ui.ImageByteFormat.png);
      if (data == null) throw StateError('Không thể crop ảnh');
      return data.buffer.asUint8List();
    } finally { cropped.dispose(); }
  }

  Future<void> _save() async {
    if (_busy) return;
    setState(() { _busy = true; _error = null; });
    try {
      final bytes = _bytes;
      if (bytes == null) throw const FormatException('Hãy chọn ảnh.');
      await CustomBitService(ref.read(bitRepositoryProvider)).create(
        nameVi: _nameVi.text, nameEn: _nameEn.text,
        facts: _facts.map((c) => c.text).toList(),
        imageBytes: _crop ? await _croppedBytes() : bytes,
        approved: _approved,
      );
      // The existing category limit remains authoritative.
      try {
        await ref.read(homeProvider.notifier).addCategory('custom');
      } catch (_) {
        // The Bit is already saved; the category can be added later.
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Đã tạo Bit. Nếu chưa thấy, hãy thêm danh mục Riêng của bé.')));
      Navigator.pop(context, true);
    } catch (e) {
      if (mounted) setState(() => _error = e is FormatException ? e.message : 'Không thể lưu thẻ. Hãy thử lại.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tạo Bit riêng')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        TextField(controller: _nameVi, onChanged: (_) => setState(() => _approved = false), decoration: const InputDecoration(labelText: 'Tên tiếng Việt *')),
        TextField(controller: _nameEn, onChanged: (_) => setState(() => _approved = false), decoration: const InputDecoration(labelText: 'Tên tiếng Anh *')),
        for (var i = 0; i < 3; i++)
          TextField(controller: _facts[i], onChanged: (_) => setState(() => _approved = false), decoration: InputDecoration(labelText: 'Dữ kiện tầng ${i + 1} *')),
        const SizedBox(height: 16),
        OutlinedButton.icon(onPressed: _busy ? null : _pick, icon: const Icon(Icons.photo_library), label: const Text('Chọn ảnh từ thư viện')),
        if (_bytes != null) ...[
          SwitchListTile(title: const Text('Crop vuông thủ công'), value: _crop,
            onChanged: _busy ? null : (v) => setState(() { _crop = v; _approved = false; })),
          if (_crop)
            const Text('Kéo ảnh để chọn vùng vuông. Bỏ crop để giữ toàn ảnh.'),
          SizedBox(height: 250, child: _crop
            ? LayoutBuilder(builder: (context, constraints) {
                return GestureDetector(
                  onPanUpdate: _busy ? null : (d) => setState(() {
                    final image = _image!;
                    final side = image.width < image.height ? image.width : image.height;
                    final scale = constraints.biggest.shortestSide / side;
                    final dx = (image.width - side) * scale;
                    final dy = (image.height - side) * scale;
                    _position = Offset(dx == 0 ? .5 : (_position.dx - d.delta.dx / dx).clamp(0.0, 1.0),
                        dy == 0 ? .5 : (_position.dy - d.delta.dy / dy).clamp(0.0, 1.0));
                    _approved = false;
                  }),
                  child: Center(child: AspectRatio(aspectRatio: 1,
                    child: ClipRect(child: Image.memory(_bytes!, fit: BoxFit.cover,
                      alignment: Alignment(_position.dx * 2 - 1, _position.dy * 2 - 1))))));
              })
            : Image.memory(_bytes!, fit: BoxFit.contain)),
        ],
        const SizedBox(height: 12),
        const Text('Ảnh cần ít nhất 1024px, nền trắng và rõ nét. Không có ghi âm: ứng dụng dùng giọng TTS.'),
        CheckboxListTile(value: _approved, onChanged: _busy ? null : (v) => setState(() => _approved = v ?? false),
          title: const Text('Tôi đã xem và duyệt thẻ này')),
        if (_error != null) Text(_error!, style: const TextStyle(color: Colors.red)),
        FilledButton(onPressed: _busy ? null : _save, child: const Text('Duyệt và lưu')),
      ]),
    );
  }
}
