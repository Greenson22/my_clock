import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';

import '../../../../core/presentation/widgets/base_popup_dialog.dart';
import '../../service/item_color_helper.dart';

const List<Color> kDefaultTimerNameColors = [
  Colors.red,
  Colors.pink,
  Colors.purple,
  Colors.deepPurple,
  Colors.indigo,
  Colors.blue,
  Colors.teal,
  Colors.green,
  Colors.orange,
  Colors.deepOrange,
  Colors.brown,
  Colors.blueGrey,
];

/// Menampilkan dialog pemilihan warna nama timer (roda warna, palet default, atau kombinasi huruf nama).
Future<int?> showTimerColorPickerDialog(
  BuildContext context, {
  required String timerName,
  int? initialColorValue,
}) {
  return showDialog<int?>(
    context: context,
    builder: (dialogContext) => _TimerColorPickerDialog(
      timerName: timerName,
      initialColorValue: initialColorValue,
    ),
  );
}

class _TimerColorPickerDialog extends StatefulWidget {
  final String timerName;
  final int? initialColorValue;

  const _TimerColorPickerDialog({
    required this.timerName,
    this.initialColorValue,
  });

  @override
  State<_TimerColorPickerDialog> createState() =>
      _TimerColorPickerDialogState();
}

class _TimerColorPickerDialogState extends State<_TimerColorPickerDialog> {
  late Color _selectedColor;

  @override
  void initState() {
    super.initState();
    _selectedColor = widget.initialColorValue != null
        ? Color(widget.initialColorValue!)
        : colorFromItemName(widget.timerName);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final autoColor = colorFromItemName(widget.timerName);

    return BasePopupDialog(
      title: const Row(
        children: [
          Icon(Icons.palette_rounded, color: Colors.white, size: 22),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Warna Nama Timer',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
      themeColor: colorScheme.primary,
      titleColor: Colors.white,
      content: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Preview nama timer
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: colorScheme.outlineVariant.withValues(alpha: 0.5),
                ),
              ),
              child: Text(
                widget.timerName.isEmpty ? 'Timer Baru' : widget.timerName,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: _selectedColor,
                ),
              ),
            ),
            const SizedBox(height: 12),
            // Tombol otomatis dari kombinasi huruf nama
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                icon: Icon(Icons.auto_awesome_rounded, color: autoColor),
                label: const Text('Otomatis dari Nama'),
                onPressed: () {
                  setState(() {
                    _selectedColor = autoColor;
                  });
                },
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Pilihan Warna Default',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: kDefaultTimerNameColors.map((color) {
                final isSelected =
                    _selectedColor.toARGB32() == color.toARGB32();
                return GestureDetector(
                  onTap: () => setState(() => _selectedColor = color),
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      border: isSelected
                          ? Border.all(color: colorScheme.onSurface, width: 2.5)
                          : null,
                    ),
                    child: isSelected
                        ? const Icon(Icons.check, color: Colors.white, size: 18)
                        : null,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            const Text(
              'Roda Warna',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            ),
            const SizedBox(height: 8),
            ColorPicker(
              pickerColor: _selectedColor,
              onColorChanged: (color) => setState(() => _selectedColor = color),
              enableAlpha: false,
              displayThumbColor: true,
              paletteType: PaletteType.hueWheel,
              pickerAreaHeightPercent: 0.55,
            ),
          ],
        ),
      ),
      footer: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Batal'),
            ),
            const SizedBox(width: 8),
            FilledButton(
              onPressed: () =>
                  Navigator.of(context).pop(_selectedColor.toARGB32()),
              child: const Text('Pilih'),
            ),
          ],
        ),
      ),
    );
  }
}
