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
      content: SingleChildScrollView(
        child: SizedBox(
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 颜色预览
              Container(
                width: 160,
                height: 48,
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
                      fontSize: 14,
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
              const SizedBox(height: 12),

              // 预设颜色调色板
              Text(
                '预设颜色:',
                style: GoogleFonts.notoSansSc(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: isDarkMode ? Colors.white : Colors.black87,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: _buildPresetColors(),
              ),

              const SizedBox(height: 12),

              // 自定义颜色选择器
              Text(
                '自定义颜色:',
                style: GoogleFonts.notoSansSc(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: isDarkMode ? Colors.white : Colors.black87,
                ),
              ),
              const SizedBox(height: 8),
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
  late String _hexValue;

  @override
  void initState() {
    super.initState();
    _currentColor = widget.color;
    _hexValue = _colorToHex(_currentColor);
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final isDarkMode = brightness == Brightness.dark;

    return Column(
      children: [
        // 颜色预览和十六进制输入
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isDarkMode ? Colors.grey.shade800 : Colors.grey.shade200,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              // 颜色预览方块
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: _currentColor,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isDarkMode ? Colors.white30 : Colors.grey.shade400,
                    width: 2,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '十六进制:',
                      style: GoogleFonts.notoSansSc(
                        fontSize: 14,
                        color: isDarkMode ? Colors.white70 : Colors.black54,
                      ),
                    ),
                    const SizedBox(height: 4),
                    TextField(
                      controller: TextEditingController(text: _hexValue),
                      style: GoogleFonts.notoSansSc(
                        fontSize: 16,
                        color: isDarkMode ? Colors.white : Colors.black87,
                      ),
                      decoration: InputDecoration(
                        hintText: '#RRGGBB',
                        hintStyle: GoogleFonts.notoSansSc(
                          color: isDarkMode ? Colors.white30 : Colors.grey.shade500,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(
                            color: isDarkMode ? Colors.white30 : Colors.grey.shade400,
                          ),
                        ),
                      ),
                      onChanged: (value) {
                        if (value.startsWith('#') && value.length == 7) {
                          final color = _hexToColor(value);
                          if (color != null) {
                            setState(() {
                              _currentColor = color;
                              _hexValue = value;
                            });
                            widget.onColorChanged(_currentColor);
                          }
                        }
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // 预设颜色调色板（替代MaterialColorPicker）
        _buildPresetColors(),
        const SizedBox(height: 12),

        // RGB滑块（用于微调）
        _buildSlider('红', _currentColor.red, 255, (value) {
          setState(() {
            _currentColor = Color.fromARGB(
              _currentColor.alpha,
              value.round(),
              _currentColor.green,
              _currentColor.blue,
            );
            _hexValue = _colorToHex(_currentColor);
          });
          widget.onColorChanged(_currentColor);
        }),
        _buildSlider('绿', _currentColor.green, 255, (value) {
          setState(() {
            _currentColor = Color.fromARGB(
              _currentColor.alpha,
              _currentColor.red,
              value.round(),
              _currentColor.blue,
            );
            _hexValue = _colorToHex(_currentColor);
          });
          widget.onColorChanged(_currentColor);
        }),
        _buildSlider('蓝', _currentColor.blue, 255, (value) {
          setState(() {
            _currentColor = Color.fromARGB(
              _currentColor.alpha,
              _currentColor.red,
              _currentColor.green,
              value.round(),
            );
            _hexValue = _colorToHex(_currentColor);
          });
          widget.onColorChanged(_currentColor);
        }),
      ],
    );
  }

  Widget _buildPresetColors() {
    final brightness = Theme.of(context).brightness;
    final isDarkMode = brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '预设颜色:',
          style: GoogleFonts.notoSansSc(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: isDarkMode ? Colors.white : Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            // 基础颜色
            _buildColorItem(Colors.red.shade400, '红'),
            _buildColorItem(Colors.orange.shade400, '橙'),
            _buildColorItem(Colors.yellow.shade400, '黄'),
            _buildColorItem(Colors.green.shade400, '绿'),
            _buildColorItem(Colors.blue.shade400, '蓝'),
            _buildColorItem(Colors.purple.shade400, '紫'),
            _buildColorItem(Colors.pink.shade400, '粉'),
            _buildColorItem(Colors.teal.shade400, '青'),

            // 更多常用颜色
            _buildColorItem(Colors.red.shade700, '深红'),
            _buildColorItem(Colors.green.shade700, '深绿'),
            _buildColorItem(Colors.blue.shade700, '深蓝'),
            _buildColorItem(Colors.purple.shade700, '深紫'),
            _buildColorItem(Colors.grey.shade400, '灰'),
            _buildColorItem(Colors.black, '黑'),
            _buildColorItem(Colors.white, '白'),
          ],
        ),
      ],
    );
  }

  Widget _buildColorItem(Color color, String label) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _currentColor = color;
          _hexValue = _colorToHex(color);
        });
        widget.onColorChanged(color);
      },
      child: Column(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: _currentColor == color ? Colors.white : Colors.transparent,
                width: _currentColor == color ? 3 : 1,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: GoogleFonts.notoSansSc(
              fontSize: 11,
              color: Theme.of(context).brightness == Brightness.dark
                  ? Colors.white70
                  : Colors.black54,
            ),
          ),
        ],
      ),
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
          divisions: 255,
          onChanged: onChanged,
        ),
      ],
    );
  }

  String _colorToHex(Color color) {
    return '#${color.red.toRadixString(16).padLeft(2, '0')}'
        '${color.green.toRadixString(16).padLeft(2, '0')}'
        '${color.blue.toRadixString(16).padLeft(2, '0')}';
  }

  Color? _hexToColor(String hex) {
    try {
      hex = hex.replaceFirst('#', '');
      if (hex.length == 6) {
        return Color(int.parse('0xFF$hex'));
      }
    } catch (e) {
      return null;
    }
    return null;
  }
}