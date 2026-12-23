import 'package:hiddify/zephyr/features/home/widgets/z_connection_button.dart';
import 'package:material_ui/material_ui.dart';

/// Bascule entre le style classique et le style « Flamme ».
class ConnectionStyleToggle extends StatelessWidget {
  const ConnectionStyleToggle({required this.value, required this.onChanged, super.key});

  final ConnectionStyle value;
  final ValueChanged<ConnectionStyle> onChanged;

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<ConnectionStyle>(
      segments: const [
        ButtonSegment(value: ConnectionStyle.classic, icon: Icon(Icons.speed), label: Text('Classique')),
        ButtonSegment(value: ConnectionStyle.flamme, icon: Icon(Icons.local_fire_department), label: Text('Flamme')),
      ],
      selected: {value},
      onSelectionChanged: (values) {
        if (values.isEmpty) return;
        onChanged(values.first);
      },
    );
  }
}
