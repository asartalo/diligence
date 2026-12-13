import 'package:flutter/widgets.dart';

import '../../../services/diligent/tasks/task.dart';
import '../../components/d_checkbox.dart';
import '../../components/reveal_on_hover.dart';
import 'keys.dart' as keys;
import 'task_item_style.dart';

typedef CheckBoxChangeCallback = void Function(bool? done);

class const TaskCheckbox({
  super.key,
  required final TaskItemStyle _style,
  required final Task _task,
  required final double _checkBoxSize,
  required final CheckBoxChangeCallback _onChanged,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return RevealOnHover(
      child: Transform.translate(
        offset: Offset(_style.checkboxXOffset, 0),
        child: DCheckbox(
          key: keys.taskItemCheckbox,
          value: _task.done,
          size: _checkBoxSize,
          onChanged: _onChanged,
        ),
      ),
    );
  }
}
