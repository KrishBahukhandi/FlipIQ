import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../models/card_model.dart';
import '../utils/app_text_styles.dart';
import '../utils/constants.dart';

/// Opens the Add/Edit card editor as a draggable modal bottom sheet.
///
/// [onSave] is invoked for each saved card. In add mode the sheet offers
/// "Save & Add Another" (stays open, clears fields) and "Save & Done".
Future<void> showCardEditor(
  BuildContext context, {
  required String deckId,
  CardModel? existing,
  required void Function(CardModel card) onSave,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Theme.of(context).scaffoldBackgroundColor,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _CardEditorSheet(
      deckId: deckId,
      existing: existing,
      onSave: onSave,
    ),
  );
}

class _CardEditorSheet extends StatefulWidget {
  final String deckId;
  final CardModel? existing;
  final void Function(CardModel card) onSave;

  const _CardEditorSheet({
    required this.deckId,
    required this.existing,
    required this.onSave,
  });

  @override
  State<_CardEditorSheet> createState() => _CardEditorSheetState();
}

class _CardEditorSheetState extends State<_CardEditorSheet> {
  late final TextEditingController _frontController;
  late final TextEditingController _backController;
  static const _uuid = Uuid();

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    _frontController = TextEditingController(text: widget.existing?.front ?? '');
    _backController = TextEditingController(text: widget.existing?.back ?? '');
    _frontController.addListener(_onChanged);
    _backController.addListener(_onChanged);
  }

  void _onChanged() => setState(() {});

  @override
  void dispose() {
    _frontController.dispose();
    _backController.dispose();
    super.dispose();
  }

  bool get _isValid =>
      _frontController.text.trim().isNotEmpty &&
      _backController.text.trim().isNotEmpty;

  CardModel _buildCard() {
    if (_isEditing) {
      final c = widget.existing!;
      c.front = _frontController.text.trim();
      c.back = _backController.text.trim();
      return c;
    }
    return CardModel(
      id: _uuid.v4(),
      deckId: widget.deckId,
      front: _frontController.text.trim(),
      back: _backController.text.trim(),
      createdAt: DateTime.now(),
    );
  }

  void _saveAndAddAnother() {
    if (!_isValid) return;
    widget.onSave(_buildCard());
    _frontController.clear();
    _backController.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
          content: Text('Card added'), duration: Duration(milliseconds: 700)),
    );
  }

  void _saveAndDone() {
    if (!_isValid) return;
    widget.onSave(_buildCard());
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final primary = Theme.of(context).colorScheme.primary;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(_isEditing ? 'Edit Card' : 'Add Card',
                  style: AppTextStyles.h2(
                      color: Theme.of(context).textTheme.bodyLarge?.color)),
              const SizedBox(height: 20),
              _label('Front (Question)'),
              const SizedBox(height: 6),
              _field(_frontController, AppConstants.maxCardFrontLength,
                  'Enter the question...'),
              const SizedBox(height: 18),
              _label('Back (Answer)'),
              const SizedBox(height: 6),
              _field(_backController, AppConstants.maxCardBackLength,
                  'Enter the answer...'),
              const SizedBox(height: 24),
              if (_isEditing)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isValid ? _saveAndDone : null,
                    style: _filledStyle(primary),
                    child: const Text('Save'),
                  ),
                )
              else
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _isValid ? _saveAndAddAnother : null,
                        style: _outlinedStyle(primary),
                        child: const Text('Save & Add Another'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _isValid ? _saveAndDone : null,
                        style: _filledStyle(primary),
                        child: const Text('Save & Done'),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _label(String text) => Text(text,
      style: AppTextStyles.body(
              color: Theme.of(context).textTheme.bodyLarge?.color)
          .copyWith(fontWeight: FontWeight.w700));

  Widget _field(TextEditingController controller, int maxLen, String hint) {
    return TextField(
      controller: controller,
      maxLines: 4,
      minLines: 2,
      maxLength: maxLen,
      textCapitalization: TextCapitalization.sentences,
      decoration: InputDecoration(
        hintText: hint,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.buttonRadius),
        ),
      ),
    );
  }

  ButtonStyle _filledStyle(Color primary) => ElevatedButton.styleFrom(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 14),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppConstants.buttonRadius)),
      );

  ButtonStyle _outlinedStyle(Color primary) => OutlinedButton.styleFrom(
        foregroundColor: primary,
        side: BorderSide(color: primary, width: 1.5),
        padding: const EdgeInsets.symmetric(vertical: 14),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppConstants.buttonRadius)),
      );
}
