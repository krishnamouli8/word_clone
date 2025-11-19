import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart';

class AppToolbar extends StatelessWidget {
  final QuillController controller;

  const AppToolbar({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Colors.grey[300]!)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            // Undo/Redo
            QuillToolbarHistoryButton(isUndo: true, controller: controller),
            QuillToolbarHistoryButton(isUndo: false, controller: controller),
            _divider(),

            // Font & Size
            QuillToolbarFontFamilyButton(
              controller: controller,
              options: const QuillToolbarFontFamilyButtonOptions(),
            ),
            QuillToolbarFontSizeButton(
              controller: controller,
              options: const QuillToolbarFontSizeButtonOptions(),
            ),
            _divider(),

            // Basic Formatting
            QuillToolbarToggleStyleButton(attribute: Attribute.bold, controller: controller),
            QuillToolbarToggleStyleButton(attribute: Attribute.italic, controller: controller),
            QuillToolbarToggleStyleButton(attribute: Attribute.underline, controller: controller),
            QuillToolbarToggleStyleButton(attribute: Attribute.strikeThrough, controller: controller),
            _divider(),

            // Colors
            QuillToolbarColorButton(controller: controller, isBackground: false),
            QuillToolbarColorButton(controller: controller, isBackground: true),
            _divider(),

            // Alignment — REPLACED: use stable custom widget instead of QuillToolbarSelectAlignmentButton
            _AlignmentButtons(controller: controller),
            _divider(),

            // Lists
            QuillToolbarToggleStyleButton(attribute: Attribute.ol, controller: controller),
            QuillToolbarToggleStyleButton(attribute: Attribute.ul, controller: controller),
            _divider(),

            // Indent
            QuillToolbarIndentButton(controller: controller, isIncrease: true),
            QuillToolbarIndentButton(controller: controller, isIncrease: false),
            _divider(),

            // Blocks
            QuillToolbarToggleStyleButton(attribute: Attribute.blockQuote, controller: controller),
            QuillToolbarToggleStyleButton(attribute: Attribute.codeBlock, controller: controller),
          ],
        ),
      ),
    );
  }

  Widget _divider() {
    return Container(
      height: 24,
      width: 1,
      color: Colors.grey[300],
      margin: const EdgeInsets.symmetric(horizontal: 8),
    );
  }
}

/// Simple alignment buttons that work across flutter_quill versions.
/// Uses controller.formatSelection(...) with the standard alignment Attributes.
class _AlignmentButtons extends StatefulWidget {
  final QuillController controller;
  const _AlignmentButtons({required this.controller});

  @override
  State<_AlignmentButtons> createState() => _AlignmentButtonsState();
}

class _AlignmentButtonsState extends State<_AlignmentButtons> {
  String? _currentAlignment;

  @override
  void initState() {
    super.initState();
    _updateAlignment();
    widget.controller.addListener(_updateAlignment);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_updateAlignment);
    super.dispose();
  }

  void _updateAlignment() {
    final attrs = widget.controller.getSelectionStyle().attributes;
    final alignVal = attrs[Attribute.align.key]?.value as String?;
    if (mounted) {
      setState(() {
        _currentAlignment = alignVal; // null (left/default), 'center', 'right', 'justify'
      });
    }
  }

  void _applyAlignment(String? alignment) {
    // If user taps the already-selected alignment, toggle it off (set to null / left/default)
    final valueToApply = (_currentAlignment == alignment) ? null : alignment;

    // Use the Attribute.* constants for alignment if available.
    // Note: Attribute.left is represented by no 'align' attribute (null), so set to null to remove.
    if (valueToApply == null) {
      widget.controller.formatSelection(Attribute.clone(Attribute.align, null));
    } else {
      widget.controller.formatSelection(Attribute.clone(Attribute.align, valueToApply));
    }
    // controller's listener will update the UI
  }

  Widget _button(IconData icon, String? alignmentValue, String tooltip) {
    final toggled = _currentAlignment == alignmentValue ||
        (alignmentValue == null && _currentAlignment == null); // left == null
    return IconButton(
      icon: Icon(icon),
      tooltip: tooltip,
      onPressed: () => _applyAlignment(alignmentValue),
      color: toggled ? Theme.of(context).primaryColor : null,
      splashRadius: 20,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Left alignment — in Quill, 'left' is represented by removing the align attribute
        _button(Icons.format_align_left, null, 'Align left'),
        _button(Icons.format_align_center, 'center', 'Align center'),
        _button(Icons.format_align_right, 'right', 'Align right'),
        _button(Icons.format_align_justify, 'justify', 'Justify'),
      ],
    );
  }
}
