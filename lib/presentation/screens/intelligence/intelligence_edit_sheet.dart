import 'package:flutter/material.dart';
import 'package:microview/data/models/bit.dart';
import 'package:microview/domain/intelligence_edit_service.dart';

/// Mở bottom sheet sửa fact của từng Level (1–10) của một Bit (AC-25, INTE-051).
///
/// Trả về `true` nếu đã lưu thành công, `null`/`false` nếu hủy.
/// Chưa được gắn vào IntelligenceScreen: nút ✏️ mở sheet này là việc của cổng.
Future<bool?> showIntelligenceEditSheet(
  BuildContext context, {
  required Bit bit,
  IntelligenceEditService? service,
}) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => IntelligenceEditSheet(bit: bit, service: service),
  );
}

class IntelligenceEditSheet extends StatefulWidget {
  const IntelligenceEditSheet({super.key, required this.bit, this.service});

  final Bit bit;
  final IntelligenceEditService? service;

  @override
  State<IntelligenceEditSheet> createState() => _IntelligenceEditSheetState();
}

class _IntelligenceEditSheetState extends State<IntelligenceEditSheet> {
  late final IntelligenceEditService _service;
  late final List<int> _levels;
  final Map<int, TextEditingController> _controllers = {};
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? IntelligenceEditService();
    final programs = [...widget.bit.intelligencePrograms]
      ..sort((a, b) => a.level.compareTo(b.level));
    _levels = [for (final p in programs) p.level];
    for (final p in programs) {
      _controllers[p.level] = TextEditingController(text: p.fact);
    }
  }

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  bool get _canSave =>
      !_saving &&
      _controllers.values.every(
          (c) => IntelligenceEditService.isValidFact(c.text));

  Future<void> _save() async {
    if (!_canSave) return;
    setState(() => _saving = true);
    final facts = {
      for (final level in _levels) level: _controllers[level]!.text.trim(),
    };
    try {
      await _service.updateFacts(widget.bit.id, facts);
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Không thể lưu. Vui lòng thử lại.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.of(context).size.height * 0.8;
    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Sửa dữ kiện: ${widget.bit.nameVi}',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: _levels.length,
                itemBuilder: (context, index) {
                  final level = _levels[index];
                  final controller = _controllers[level]!;
                  final empty =
                      !IntelligenceEditService.isValidFact(controller.text);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: TextField(
                      key: Key('intel-edit-field-$level'),
                      controller: controller,
                      minLines: 1,
                      maxLines: 3,
                      enabled: !_saving,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        labelText: 'Level $level',
                        errorText: empty ? 'Dữ kiện không được để trống' : null,
                        border: const OutlineInputBorder(),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  key: const Key('intel-edit-cancel'),
                  onPressed:
                      _saving ? null : () => Navigator.pop(context, false),
                  child: const Text('Hủy'),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  key: const Key('intel-edit-save'),
                  onPressed: _canSave ? _save : null,
                  child: _saving
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Lưu'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
