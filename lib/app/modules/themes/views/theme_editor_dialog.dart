// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/theme/theme_catalog.dart';

Future<AppThemeInfo?> showThemeEditorDialog(
  BuildContext context, {
  AppThemeInfo? existing,
}) async {
  final base = existing ?? ThemeCatalog.byId(ThemeCatalog.defaultThemeId);
  return showDialog<AppThemeInfo>(
    context: context,
    builder: (ctx) => _ThemeEditorDialog(
      existingId: existing?.id,
      initialName: existing?.name ?? 'My Theme',
      initialCanvas: base.canvas,
      initialSurface: base.surface,
      initialPrimary: base.primary,
      initialSecondary: base.secondary,
      initialContent: base.content,
    ),
  );
}

class _ThemeEditorDialog extends StatefulWidget {
  const _ThemeEditorDialog({
    this.existingId,
    required this.initialName,
    required this.initialCanvas,
    required this.initialSurface,
    required this.initialPrimary,
    required this.initialSecondary,
    required this.initialContent,
  });

  final String? existingId;
  final String initialName;
  final Color initialCanvas;
  final Color initialSurface;
  final Color initialPrimary;
  final Color initialSecondary;
  final Color initialContent;

  @override
  State<_ThemeEditorDialog> createState() => _ThemeEditorDialogState();
}

class _ThemeEditorDialogState extends State<_ThemeEditorDialog> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _canvasCtrl;
  late final TextEditingController _surfaceCtrl;
  late final TextEditingController _primaryCtrl;
  late final TextEditingController _secondaryCtrl;
  late final TextEditingController _contentCtrl;

  late Color _canvas;
  late Color _surface;
  late Color _primary;
  late Color _secondary;
  late Color _content;

  static const _swatches = [
    Color(0xFF0A1018),
    Color(0xFF101822),
    Color(0xFF000000),
    Color(0xFFFFFFFF),
    Color(0xFFF0F8FD),
    Color(0xFF22D3EE),
    Color(0xFF39FF14),
    Color(0xFFF03A47),
    Color(0xFFFF79C6),
    Color(0xFFBD93F9),
    Color(0xFFE95420),
    Color(0xFFE0EEF8),
    Color(0xFF111312),
  ];

  @override
  void initState() {
    super.initState();
    _canvas = widget.initialCanvas;
    _surface = widget.initialSurface;
    _primary = widget.initialPrimary;
    _secondary = widget.initialSecondary;
    _content = widget.initialContent;

    _nameCtrl = TextEditingController(text: widget.initialName);
    _canvasCtrl = TextEditingController(text: ThemeCatalog.toHex(_canvas));
    _surfaceCtrl = TextEditingController(text: ThemeCatalog.toHex(_surface));
    _primaryCtrl = TextEditingController(text: ThemeCatalog.toHex(_primary));
    _secondaryCtrl =
        TextEditingController(text: ThemeCatalog.toHex(_secondary));
    _contentCtrl = TextEditingController(text: ThemeCatalog.toHex(_content));
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _canvasCtrl.dispose();
    _surfaceCtrl.dispose();
    _primaryCtrl.dispose();
    _secondaryCtrl.dispose();
    _contentCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.existingId == null ? 'Create Theme' : 'Edit Theme'),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Live preview card
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _canvas,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: _content.withValues(alpha: 0.25)),
                ),
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: _surface,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 14,
                        backgroundColor: _primary,
                        child: Icon(
                          Icons.shield,
                          size: 16,
                          color: _primary.computeLuminance() > 0.45
                              ? Colors.black
                              : Colors.white,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _nameCtrl.text.trim().isEmpty
                              ? 'My Theme'
                              : _nameCtrl.text.trim(),
                          style: TextStyle(
                            color: _content,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: _secondary.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'Preview',
                          style: TextStyle(color: _secondary, fontSize: 11),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _nameCtrl,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  labelText: 'Theme Name',
                  isDense: true,
                ),
              ),
              const SizedBox(height: 10),
              _ColorRow(
                label: 'Background',
                controller: _canvasCtrl,
                color: _canvas,
                swatches: _swatches,
                onPicked: (c) => setState(() => _canvas = c),
              ),
              _ColorRow(
                label: 'Surface',
                controller: _surfaceCtrl,
                color: _surface,
                swatches: _swatches,
                onPicked: (c) => setState(() => _surface = c),
              ),
              _ColorRow(
                label: 'Primary',
                controller: _primaryCtrl,
                color: _primary,
                swatches: _swatches,
                onPicked: (c) => setState(() => _primary = c),
              ),
              _ColorRow(
                label: 'Secondary',
                controller: _secondaryCtrl,
                color: _secondary,
                swatches: _swatches,
                onPicked: (c) => setState(() => _secondary = c),
              ),
              _ColorRow(
                label: 'Text',
                controller: _contentCtrl,
                color: _content,
                swatches: _swatches,
                onPicked: (c) => setState(() => _content = c),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            final name = _nameCtrl.text.trim().isEmpty
                ? 'My Theme'
                : _nameCtrl.text.trim();
            final id = widget.existingId ??
                '${ThemeCatalog.customPrefix}${DateTime.now().millisecondsSinceEpoch}';
            final isDark = _canvas.computeLuminance() < 0.45;
            Navigator.of(context).pop(
              AppThemeInfo(
                id: id,
                name: name,
                group: 'My Themes',
                isDark: isDark,
                surface: _surface,
                canvas: _canvas,
                primary: _primary,
                secondary: _secondary,
                accent: _secondary,
                content: _content,
              ),
            );
          },
          child: const Text('Save & Apply'),
        ),
      ],
    );
  }
}

class _ColorRow extends StatelessWidget {
  const _ColorRow({
    required this.label,
    required this.controller,
    required this.color,
    required this.swatches,
    required this.onPicked,
  });

  final String label;
  final TextEditingController controller;
  final Color color;
  final List<Color> swatches;
  final ValueChanged<Color> onPicked;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: Colors.grey.withValues(alpha: 0.5)),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 84,
                child: Text(label, style: const TextStyle(fontSize: 13)),
              ),
              Expanded(
                child: TextField(
                  controller: controller,
                  style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
                  decoration: const InputDecoration(
                    isDense: true,
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  ),
                  onChanged: (val) {
                    final parsed = ThemeCatalog.parseHex(val);
                    if (parsed != null) onPicked(parsed);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: swatches
                  .map(
                    (s) => GestureDetector(
                      onTap: () {
                        controller.text = ThemeCatalog.toHex(s);
                        onPicked(s);
                      },
                      child: Container(
                        width: 18,
                        height: 18,
                        margin: const EdgeInsets.only(right: 5),
                        decoration: BoxDecoration(
                          color: s,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: s == color
                                ? Theme.of(context).colorScheme.primary
                                : Colors.grey.withValues(alpha: 0.4),
                            width: s == color ? 2 : 1,
                          ),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }
}
