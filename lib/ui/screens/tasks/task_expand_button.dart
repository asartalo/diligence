import 'package:material_ui/material_ui.dart';

import '../../../services/diligent/tasks/task.dart';
import '../../../utils/types.dart';
import '../../components/reveal_on_hover.dart';
import 'keys.dart' as keys;

class TaskExpandButton extends StatelessWidget {
  final Task task;
  final TaskCallback onToggleExpandTask;
  const new({super.key, required this.task, required this.onToggleExpandTask});

  @override
  Widget build(BuildContext context) {
    return RevealOnHover(
      child: IconButton(
        key: keys.taskExpandButton,
        icon: Icon(task.expanded ? Icons.expand_less : Icons.expand_more),
        onPressed: () {
          onToggleExpandTask(task);
        },
      ),
    );
  }
}
