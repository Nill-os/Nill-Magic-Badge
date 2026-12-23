import 'package:badgemagic/constants.dart';
import 'package:badgemagic/models/mode.dart';
import 'package:badgemagic/models/speed.dart';
import 'package:badgemagic/providers/animation_builder_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class AnimationBuilderScreen extends StatefulWidget {
  const AnimationBuilderScreen({super.key});

  @override
  State<AnimationBuilderScreen> createState() => _AnimationBuilderScreenState();
}

class _AnimationBuilderScreenState extends State<AnimationBuilderScreen> {
  late AnimationBuilderProvider _provider;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _provider = context.read<AnimationBuilderProvider>();
  }

  @override
  void dispose() {
    _provider.stop(notify: false);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AnimationBuilderProvider>();
    final frames = provider.frames;
    final current = provider.currentFrame;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Animation builder'),
        actions: [
          IconButton(
            tooltip: 'Add frame',
            icon: const Icon(Icons.add),
            onPressed: provider.addFrame,
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            height: 96,
            margin: const EdgeInsets.all(12),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: colorBorder),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  current?.text ?? 'No frames',
                  key: const ValueKey('animation-preview'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: colorPrimary,
                    fontSize: 28,
                    fontFamily: 'monospace',
                  ),
                ),
                if (current != null)
                  Text(
                    'Frame ${provider.currentIndex + 1} of ${frames.length}, '
                    '${current.mode.name}, '
                    'speed ${Speed.getIntValue(current.speed)}',
                    style: const TextStyle(color: colorTextMuted),
                  ),
              ],
            ),
          ),
          Expanded(
            child: frames.isEmpty
                ? const Center(child: Text('Tap + to add a frame'))
                : ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    children: [
                      for (var i = 0; i < frames.length; i++)
                        _FrameCard(
                          key: ValueKey(frames[i].id),
                          number: i + 1,
                          frame: frames[i],
                        ),
                    ],
                  ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: FilledButton.icon(
            icon: Icon(provider.isPlaying ? Icons.stop : Icons.play_arrow),
            label: Text(provider.isPlaying ? 'Stop' : 'Play'),
            onPressed: frames.isEmpty
                ? null
                : provider.isPlaying
                    ? provider.stop
                    : provider.play,
          ),
        ),
      ),
    );
  }
}

class _FrameCard extends StatelessWidget {
  final int number;
  final AnimationFrame frame;

  const _FrameCard({super.key, required this.number, required this.frame});

  @override
  Widget build(BuildContext context) {
    final provider = context.read<AnimationBuilderProvider>();
    final seconds = (frame.durationMs / 1000).toStringAsFixed(1);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    initialValue: frame.text,
                    decoration: InputDecoration(labelText: 'Frame $number'),
                    onChanged: (text) =>
                        provider.updateFrame(frame.id, text: text),
                  ),
                ),
                IconButton(
                  tooltip: 'Remove frame',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => provider.removeFrame(frame.id),
                ),
              ],
            ),
            Row(
              children: [
                const SizedBox(width: 72, child: Text('Mode')),
                Expanded(
                  child: DropdownButton<Mode>(
                    isExpanded: true,
                    value: frame.mode,
                    items: [
                      for (final mode in Mode.values)
                        DropdownMenuItem(value: mode, child: Text(mode.name)),
                    ],
                    onChanged: (mode) =>
                        provider.updateFrame(frame.id, mode: mode),
                  ),
                ),
              ],
            ),
            Row(
              children: [
                SizedBox(
                    width: 72,
                    child: Text('Speed ${Speed.getIntValue(frame.speed)}')),
                Expanded(
                  child: Slider(
                    min: 0,
                    max: Speed.values.length - 1,
                    divisions: Speed.values.length - 1,
                    value: frame.speed.index.toDouble(),
                    onChanged: (value) => provider.updateFrame(frame.id,
                        speed: Speed.values[value.round()]),
                  ),
                ),
              ],
            ),
            Row(
              children: [
                SizedBox(width: 72, child: Text('${seconds}s')),
                Expanded(
                  child: Slider(
                    min: AnimationBuilderProvider.minDurationMs.toDouble(),
                    max: AnimationBuilderProvider.maxDurationMs.toDouble(),
                    divisions: 19,
                    value: frame.durationMs.toDouble(),
                    onChanged: (value) => provider.updateFrame(frame.id,
                        durationMs: value.round()),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
