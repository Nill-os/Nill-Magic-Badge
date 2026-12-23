import 'package:badgemagic/providers/multiline_text_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class MultilineTextEditor extends StatelessWidget {
  const MultilineTextEditor({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MultilineTextProvider>();
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          alignment: WrapAlignment.center,
          children: [
            for (var count = 1;
                count <= MultilineTextProvider.maxLines;
                count++)
              ChoiceChip(
                label: Text('$count'),
                tooltip: count == 1 ? '1 line' : '$count lines',
                selected: provider.lineCount == count,
                onSelected: (_) => provider.setLineCount(count),
              ),
          ],
        ),
        for (var i = 0; i < provider.lineCount; i++)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: TextFormField(
              key: ValueKey('multiline-$i'),
              initialValue: provider.lines[i],
              decoration: InputDecoration(
                labelText: 'Line ${i + 1}',
                border: const OutlineInputBorder(),
              ),
              onChanged: (text) => provider.setLine(i, text),
            ),
          ),
      ],
    );
  }
}
