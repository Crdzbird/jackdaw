import 'package:jackdaw_flutter/src/material/material.dart';
import 'package:jackdaw_flutter/src/ui/builders/ui_leaf.dart';
import 'package:jackdaw_flutter/src/ui/ui_node.dart';
import 'package:jackdaw_flutter/src/ui/ui_node_values.dart';

/// A Slider component bound to the data model. Without steps it moves in
/// whole numbers when its bounds are whole and more than one apart.
Widget uiSliderWidget(UiNode node) {
  final min = node.number('min') ?? 0;
  final max = (node.number('max') ?? 1).clamp(min, double.infinity);
  final steps = node.number('steps')?.round();
  final label = node.text('label');
  final value = (node.number('value') ?? min).clamp(min, max);
  return uiLeaf(
    Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null) Text('$label: ${_shown(value)}'),
        Slider(
          value: value,
          min: min,
          max: max,
          divisions: _divisions(steps, min, max),
          label: _shown(value),
          onChanged: max == min ? null : (value) => node.write('value', value),
        ),
      ],
    ),
  );
}

int? _divisions(int? steps, num min, num max) {
  final range = max - min;
  if (steps != null) return steps < 1 || range == 0 ? null : steps;
  final whole = min == min.roundToDouble() && max == max.roundToDouble();
  return whole && range > 1 && range <= 1000 ? range.round() : null;
}

String _shown(num value) => value == value.roundToDouble()
    ? value.round().toString()
    : value.toStringAsFixed(1);

/// A DateTimeInput component: a tile that picks a date, a time or both
/// and writes an ISO 8601 value.
Widget uiDateTimeWidget(UiNode node) => Builder(
  builder: (context) {
    final value = node.text('value');
    return uiLeaf(
      ListTile(
        title: Text(node.text('label') ?? 'Date'),
        subtitle: Text(value == null || value.isEmpty ? 'Not set' : value),
        trailing: const Icon(Icons.calendar_today),
        onTap: () => _pick(context, node),
      ),
    );
  },
);

Future<void> _pick(BuildContext context, UiNode node) async {
  final time = node.truth('enableTime');
  final date = node.truth('enableDate') || !time;
  final current = DateTime.tryParse(node.text('value') ?? '') ?? DateTime.now();
  final first = DateTime.tryParse(node.text('min') ?? '') ?? DateTime(1900);
  final end = DateTime.tryParse(node.text('max') ?? '') ?? DateTime(2100);
  final last = end.isBefore(first) ? DateTime(first.year + 100) : end;
  final day = date
      ? await showDatePicker(
          context: context,
          initialDate: switch (current) {
            _ when current.isBefore(first) => first,
            _ when current.isAfter(last) => last,
            _ => current,
          },
          firstDate: first,
          lastDate: last,
        )
      : current;
  if (day == null || !context.mounted) return;
  final clock = time
      ? await showTimePicker(
          context: context,
          initialTime: TimeOfDay.fromDateTime(current),
        )
      : null;
  if (time && clock == null) return;
  String two(int n) => '$n'.padLeft(2, '0');
  final ymd = '${day.year}-${two(day.month)}-${two(day.day)}';
  final hm = clock == null ? '' : '${two(clock.hour)}:${two(clock.minute)}';
  node.write('value', switch ((date, time)) {
    (true, true) => '${ymd}T$hm:00',
    (false, true) => hm,
    _ => ymd,
  });
}
