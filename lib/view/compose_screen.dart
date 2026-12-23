import 'package:badgemagic/constants.dart';
import 'package:badgemagic/providers/compose_provider.dart';
import 'package:badgemagic/providers/custom_font_provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class ComposeScreen extends StatelessWidget {
  const ComposeScreen({super.key});

  Future<void> _addImage(BuildContext context, ImageSource source) async {
    final provider = context.read<ComposeProvider>();
    final messenger = ScaffoldMessenger.of(context);
    var added = false;
    try {
      final file = await ImagePicker()
          .pickImage(source: source, maxWidth: 440, maxHeight: 440);
      if (file == null) return;
      added = provider.addImage(await file.readAsBytes(), name: file.name);
    } catch (_) {
      added = false;
    }
    if (!added) {
      messenger.showSnackBar(
          const SnackBar(content: Text('Could not load that image')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ComposeProvider>();
    context.watch<CustomFontProvider?>();
    final layers = provider.layers;
    final hasCamera = ImagePicker().supportsImageSource(ImageSource.camera);
    return Scaffold(
      appBar: AppBar(title: const Text('Compose')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: AspectRatio(
              aspectRatio: ComposeProvider.columns / ComposeProvider.rows,
              child: ColoredBox(
                color: Colors.black,
                child:
                    CustomPaint(painter: _GridPainter(provider.generateGrid())),
              ),
            ),
          ),
          Wrap(
            spacing: 8,
            alignment: WrapAlignment.center,
            children: [
              OutlinedButton.icon(
                icon: const Icon(Icons.text_fields),
                label: const Text('Add text'),
                onPressed: () => provider.addText(''),
              ),
              OutlinedButton.icon(
                icon: const Icon(Icons.image_outlined),
                label: const Text('Gallery'),
                onPressed: () => _addImage(context, ImageSource.gallery),
              ),
              if (hasCamera)
                OutlinedButton.icon(
                  icon: const Icon(Icons.photo_camera_outlined),
                  label: const Text('Camera'),
                  onPressed: () => _addImage(context, ImageSource.camera),
                ),
            ],
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(12),
              children: [
                for (final layer in layers)
                  _LayerCard(key: ValueKey(layer.id), layer: layer),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LayerCard extends StatelessWidget {
  final ComposeLayer layer;

  const _LayerCard({super.key, required this.layer});

  Widget _slider(String label, int value, int min, int max,
          ValueChanged<int> onChanged) =>
      Row(
        children: [
          SizedBox(width: 88, child: Text('$label $value')),
          Expanded(
            child: Slider(
              min: min.toDouble(),
              max: max.toDouble(),
              divisions: max - min,
              value: value.toDouble(),
              onChanged: (next) => onChanged(next.round()),
            ),
          ),
        ],
      );

  @override
  Widget build(BuildContext context) {
    final provider = context.read<ComposeProvider>();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: layer.type == ComposeLayerType.text
                      ? TextFormField(
                          initialValue: layer.content,
                          decoration: const InputDecoration(labelText: 'Text'),
                          onChanged: (text) =>
                              provider.updateLayer(layer.id, content: text),
                        )
                      : Text(layer.content,
                          maxLines: 1, overflow: TextOverflow.ellipsis),
                ),
                IconButton(
                  tooltip: 'Remove layer',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => provider.removeLayer(layer.id),
                ),
              ],
            ),
            _slider('X', layer.x, 0, ComposeProvider.columns - 1,
                (x) => provider.updateLayer(layer.id, x: x)),
            _slider(
                'Y',
                layer.y,
                1 - ComposeProvider.rows,
                ComposeProvider.rows - 1,
                (y) => provider.updateLayer(layer.id, y: y)),
            _slider('Width', layer.width, 1, ComposeProvider.columns,
                (width) => provider.updateLayer(layer.id, width: width)),
          ],
        ),
      ),
    );
  }
}

class _GridPainter extends CustomPainter {
  final List<List<bool>> grid;

  const _GridPainter(this.grid);

  @override
  void paint(Canvas canvas, Size size) {
    final cellWidth = size.width / ComposeProvider.columns;
    final cellHeight = size.height / ComposeProvider.rows;
    final on = Paint()..color = colorPrimary;
    final off = Paint()..color = const Color(0xFF1A2030);
    for (var r = 0; r < grid.length; r++) {
      for (var c = 0; c < grid[r].length; c++) {
        canvas.drawRect(
          Rect.fromLTWH(c * cellWidth, r * cellHeight, cellWidth * 0.85,
              cellHeight * 0.85),
          grid[r][c] ? on : off,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_GridPainter oldDelegate) => true;
}
