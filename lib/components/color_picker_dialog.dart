import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ColorPickerDialog extends StatefulWidget {
  final Color initialColor;
  final ValueChanged<Color> onColorChanged;

  const ColorPickerDialog({
    super.key,
    required this.initialColor,
    required this.onColorChanged,
  });

  @override
  State<ColorPickerDialog> createState() => _ColorPickerDialogState();
}

class _ColorPickerDialogState extends State<ColorPickerDialog> {
  late Color _selectedColor;

  @override
  void initState() {
    super.initState();
    _selectedColor = widget.initialColor;
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final isDarkMode = brightness == Brightness.dark;

    return AlertDialog(
      title: Text(
        '选择主题颜色',
        style: GoogleFonts.notoSansSc(
          color: isDarkMode ? Colors.white : Colors.black87,
          fontWeight: FontWeight.bold,
        ),
      ),
      backgroundColor: isDarkMode ? Color.fromRGBO(30, 30, 30, 1) : Colors.white,
      content: SizedBox(
        width: double.maxFinite,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 颜色预览
            Container(
              width: 200,
              height: 60,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: _generatePreviewColors(_selectedColor),
                ),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isDarkMode ? Colors.white30 : Colors.grey.shade300,
                  width: 1,
                ),
              ),
              child: Center(
                child: Text(
                  '主题预览',
                  style: GoogleFonts.notoSansSc(
                    color: _getContrastColor(_selectedColor),
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    shadows: [
                      Shadow(
                        blurRadius: 4,
                        color: Colors.black.withAlpha(128),
                        offset: const Offset(1, 1),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // 预设颜色调色板
            Text(
              '预设颜色:',
              style: GoogleFonts.notoSansSc(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: isDarkMode ? Colors.white : Colors.black87,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _buildPresetColors(),
            ),

            const SizedBox(height: 20),

            // 自定义颜色选择器
            Text(
              '自定义颜色:',
              style: GoogleFonts.notoSansSc(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: isDarkMode ? Colors.white : Colors.black87,
              ),
            ),
            const SizedBox(height: 10),
            ColorPicker(
              color: _selectedColor,
              onColorChanged: (color) {
                setState(() {
                  _selectedColor = color;
                });
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(
            '取消',
            style: GoogleFonts.notoSansSc(
              color: isDarkMode ? Colors.white70 : Colors.black54,
            ),
          ),
        ),
        ElevatedButton(
          onPressed: () {
            widget.onColorChanged(_selectedColor);
            Navigator.of(context).pop();
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: _selectedColor,
            foregroundColor: _getContrastColor(_selectedColor),
          ),
          child: Text(
            '应用',
            style: GoogleFonts.notoSansSc(fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }

  List<Color> _generatePreviewColors(Color baseColor) {
    final hsl = HSLColor.fromColor(baseColor);
    return [
      hsl.withLightness(hsl.lightness * 0.3).toColor(),
      hsl.withLightness(hsl.lightness * 0.6).toColor(),
      hsl.withLightness(hsl.lightness * 0.9).toColor(),
    ];
  }

  Color _getContrastColor(Color color) {
    final luminance = color.computeLuminance();
    return luminance > 0.5 ? Colors.black : Colors.white;
  }

  List<Widget> _buildPresetColors() {
    final presetColors = [
      Colors.blue.shade300,      // 淡蓝
      Colors.green.shade300,     // 淡绿
      Colors.pink.shade300,      // 淡粉
      Colors.orange.shade300,    // 淡橙
      Colors.purple.shade300,    // 淡紫
      Colors.teal.shade300,      // 淡青
      Colors.indigo.shade300,    // 淡靛
      Colors.cyan.shade300,      // 淡青蓝
    ];

    return presetColors.map((color) {
      return GestureDetector(
        onTap: () {
          setState(() {
            _selectedColor = color;
          });
        },
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(20),
            border: _selectedColor == color
                ? Border.all(color: Colors.white, width: 3)
                : null,
          ),
        ),
      );
    }).toList();
  }
}

class ColorPicker extends StatefulWidget {
  final Color color;
  final ValueChanged<Color> onColorChanged;

  const ColorPicker({
    super.key,
    required this.color,
    required this.onColorChanged,
  });

  @override
  State<ColorPicker> createState() => _ColorPickerState();
}

class _ColorPickerState extends State<ColorPicker> {
  late Color _currentColor;

  @override
  void initState() {
    super.initState();
    _currentColor = widget.color;
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final isDarkMode = brightness == Brightness.dark;

    return Column(
      children: [
        // RGB滑块
        _buildSlider('红', _getValidValue(_currentColor.red * 255.0), 255, (value) {
          setState(() {
            _currentColor = Color.fromARGB(
              _getValidValue(_currentColor.alpha * 255.0),
              _getValidValue(value),
              _getValidValue(_currentColor.green * 255.0),
              _getValidValue(_currentColor.blue * 255.0),
            );
          });
          widget.onColorChanged(_currentColor);
        }),
        _buildSlider('绿', _getValidValue(_currentColor.green * 255.0), 255, (value) {
          setState(() {
            _currentColor = Color.fromARGB(
              _getValidValue(_currentColor.alpha * 255.0),
              _getValidValue(_currentColor.red * 255.0),
              _getValidValue(value),
              _getValidValue(_currentColor.blue * 255.0),
            );
          });
          widget.onColorChanged(_currentColor);
        }),
        _buildSlider('蓝', _getValidValue(_currentColor.blue * 255.0), 255, (value) {
          setState(() {
            _currentColor = Color.fromARGB(
              _getValidValue(_currentColor.alpha * 255.0),
              _getValidValue(_currentColor.red * 255.0),
              _getValidValue(_currentColor.green * 255.0),
              _getValidValue(value),
            );
          });
          widget.onColorChanged(_currentColor);
        }),
      ],
    );
  }

  Widget _buildSlider(String label, int value, int max, ValueChanged<double> onChanged) {
    final brightness = Theme.of(context).brightness;
    final isDarkMode = brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$label: $value',
          style: GoogleFonts.notoSansSc(
            fontSize: 14,
            color: isDarkMode ? Colors.white : Colors.black87,
          ),
        ),
        Slider(
          value: value.toDouble(),
          min: 0,
          max: max.toDouble(),
          onChanged: onChanged,
        ),
      ],
    );
  }

  // 确保值在有效范围内
  int _getValidValue(double value) {
    return value.round().clamp(0, 255);
  }
}