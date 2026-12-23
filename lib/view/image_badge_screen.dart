import 'dart:typed_data';

import 'package:badgemagic/constants.dart';
import 'package:badgemagic/providers/image_converter_provider.dart';
import 'package:badgemagic/view/widgets/badge_paint.dart';
import 'package:material_ui/material_ui.dart';

class ImageBadgeScreen extends StatefulWidget {
  final Future<Uint8List?> Function() pickImage;

  const ImageBadgeScreen({
    super.key,
    this.pickImage = ImageToBadgeConverter.pickImageBytes,
  });

  @override
  State<ImageBadgeScreen> createState() => _ImageBadgeScreenState();
}

class _ImageBadgeScreenState extends State<ImageBadgeScreen> {
  Uint8List? _bytes;
  int _threshold = 128;
  List<List<bool>> _grid =
      List.generate(11, (_) => List.generate(44, (_) => false));

  Future<void> _pick() async {
    final bytes = await widget.pickImage();
    if (bytes == null || !mounted) return;
    if (!_convert(bytes, _threshold)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not read that image')),
      );
    }
  }

  bool _convert(Uint8List bytes, int threshold) {
    final grid =
        ImageToBadgeConverter.convertBytesToGrid(bytes, threshold: threshold);
    if (grid == null) return false;
    setState(() {
      _bytes = bytes;
      _threshold = threshold;
      _grid = grid;
    });
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final bytes = _bytes;
    return Scaffold(
      appBar: AppBar(title: const Text('Image to badge')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            AspectRatio(
              aspectRatio: 3.2,
              child: CustomPaint(painter: BadgePaint(grid: _grid)),
            ),
            const SizedBox(height: 16),
            Text('Threshold: $_threshold',
                style: const TextStyle(color: colorTextStrong)),
            Slider(
              value: _threshold.toDouble(),
              max: 255,
              divisions: 255,
              onChanged: bytes == null
                  ? null
                  : (value) => _convert(bytes, value.round()),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _pick,
              icon: const Icon(Icons.image_outlined),
              label: const Text('Pick image'),
            ),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: bytes == null
                  ? null
                  : () => Navigator.pop(context, imageGridToHex(_grid)),
              child: const Text('Apply to badge'),
            ),
          ],
        ),
      ),
    );
  }
}
