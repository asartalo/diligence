// Diligence - A Task Management App
//
// Copyright (C) 2024 Wayne Duran <asartalo@gmail.com>
//
// This program is free software: you can redistribute it and/or modify it under
// the terms of the GNU General Public License as published by the Free Software
// Foundation, either version 3 of the License, or (at your option) any later
// version.
//
// This program is distributed in the hope that it will be useful, but WITHOUT
// ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS
// FOR A PARTICULAR PURPOSE. See the GNU General Public License for more details.
//
// You should have received a copy of the GNU General Public License along with
// this program. If not, see <https://www.gnu.org/licenses/>.

import 'package:material_ui/material_ui.dart';

import '../../../models/commands/commands.dart';
import '../../../services/diligent/tasks/tasks.dart';
import '../../../services/diligent/diligent.dart';
import '../../../utils/clock.dart';
import '../../../utils/types.dart';
import '../../colors.dart' as colors;
import '../../components/reveal_on_hover.dart';
import '../../components/d_checkbox.dart';
import 'keys.dart' as keys;
import 'task_breadcrumbs.dart';
import 'task_checkbox.dart';
import 'task_expand_button.dart';
import 'task_item_style.dart';
import 'task_menu.dart';
import 'task_menu_items.dart';

typedef TaskAncestorsCallback = Future<List<Task>> Function(Task task);
typedef TaskItemBuilder = TaskItem Function({
  int? childrenCount,
  bool focused,
  TaskAncestorsCallback? getAncestors,
  Key? key,
  int? level,
  double levelScale,
  required TaskCommandCallback onCommand,
  required TaskCallback onRequestTask,
  TaskCallback? onToggleExpandTask,
  required TaskCallback onUpdateTask,
  bool showAncestry,
  TaskItemStyle style,
  required Task task,
});

class TaskItem extends StatefulWidget {
  final Task task;
  final TaskCallback onUpdateTask;
  final TaskCallback onRequestTask;
  final TaskCommandCallback onCommand;
  final TaskCallback? onToggleExpandTask;
  final TaskAncestorsCallback? getAncestors;
  final bool focused;
  final bool showAncestry;
  final int? level;
  final double levelScale;
  final int? childrenCount;
  final TaskItemStyle style;
  final Clock clock;
  final Diligent diligent;
  final TaskMenuItems menuItems = const TaskMenuItems();

  const TaskItem({
    super.key,
    required this.task,
    required this.onUpdateTask,
    required this.onRequestTask,
    required this.onCommand,
    required this.clock,
    required this.diligent,
    this.getAncestors,
    this.focused = false,
    this.showAncestry = false,
    this.onToggleExpandTask,
    this.level,
    this.levelScale = 30.0,
    this.childrenCount,
    this.style = normalTaskItemStyle,
  });

  static TaskItemBuilder builder({
    required Clock clock,
    required Diligent diligent,
  }) {
    return ({
      Key? key,
      required Task task,
      required TaskCallback onUpdateTask,
      required TaskCallback onRequestTask,
      required TaskCommandCallback onCommand,
      TaskCallback? onToggleExpandTask,
      TaskAncestorsCallback? getAncestors,
      bool focused = false,
      bool showAncestry = false,
      int? level,
      double levelScale = 30.0,
      int? childrenCount,
      TaskItemStyle style = normalTaskItemStyle,
    }) => TaskItem(
      clock: clock,
      diligent: diligent,
      task: task,
      onUpdateTask: onUpdateTask,
      onRequestTask: onRequestTask,
      onCommand: onCommand,
      getAncestors: getAncestors,
      focused: focused,
      showAncestry: showAncestry,
      onToggleExpandTask: onToggleExpandTask,
      level: level,
      levelScale: levelScale,
      childrenCount: childrenCount,
      style: style,
    );
  }

  @override
  State<TaskItem> createState() => _TaskItemState();
}

class _TaskItemState extends State<TaskItem> {
  late FocusNode focusNode;
  late TaskCommands _commands;

  Task get task => widget.task;
  bool get focused => widget.focused;
  TaskCommandCallback get onCommand => widget.onCommand;
  Clock get clock => widget.clock;
  Diligent get diligent => widget.diligent;
  TaskItemStyle get style => widget.style;
  bool get showAncestry => widget.showAncestry;
  TaskMenuItems get menuItems => widget.menuItems;

  @override
  void initState() {
    super.initState();
    _commands = TaskCommands(widget.clock, onCommand);
    focusNode = FocusNode(
      debugLabel: 'TaskItem Focus Node ${task.id} ${task.name}',
    );
  }

  @override
  void dispose() {
    focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      key: keys.taskItem,
      onTap: () => widget.onRequestTask(task),
      focusNode: focusNode,
      focusColor: colors.secondaryColor,
      child: Container(
        padding: style.contentPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ...showAncestry ? [_breadcrumbs(context)] : [],
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [_leader(), _mainContent(), _trailer()],
            ),
          ],
        ),
      ),
    );
  }

  Expanded _mainContent() {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              task.name,
              key: keys.taskItemName,
              style: TextStyle(
                fontSize: style.nameFontSize,
                fontWeight: FontWeight.w300,
              ),
            ),
            ?_taskDetails(task.details),
          ],
        ),
      ),
    );
  }

  Widget _breadcrumbs(BuildContext context) {
    final leftSpace =
        _expandSpacerWidth +
        style.checkboxXOffset +
        // The following value is based on containerSize calculation
        // on DCheckbox
        (_checkBoxSize * dCbDefaultContainerSize / dCbDefaultSize) -
        12.0;
    return Container(
      margin: EdgeInsets.fromLTRB(leftSpace, 8.0, 0.0, 0.0),
      child: TaskBreadcrumbs(diligent: diligent, task: task),
    );
  }

  double get _levelSpace =>
      widget.level == null ? 0 : widget.level! * widget.levelScale;

  Container _leader() {
    return Container(
      margin: EdgeInsets.only(top: style.leadSpacing),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(width: _levelSpace),
          _expandTaskButton(),
          _checkbox(),
        ],
      ),
    );
  }

  RevealOnHover _trailer() {
    return RevealOnHover(
      child: Transform.translate(
        offset: Offset(0, style.trailSpacing),
        child: TaskMenu(
          onClose: focusNode.requestFocus,
          menuChildren: _menuItems(),
        ),
      ),
    );
  }

  List<Widget> _menuItems() {
    return [
      menuItems.edit(() => widget.onRequestTask(task)),
      menuItems.add(() => widget.onRequestTask(diligent.newTask(parent: task))),
      ...task is PersistedTask ? _persistedTaskMenuItems() : [],
    ];
  }

  List<Widget> _persistedTaskMenuItems() {
    return [
      menuItems.delete(() {
        _commands.delete(task as PersistedTask);
      }),
      (focused
          ? menuItems.unfocus(() => _commands.unfocus(task))
          : menuItems.focus(() => _commands.focus(task))),
    ];
  }

  double get _checkBoxSize => style.checkboxScale * 24.0;

  Widget _checkbox() {
    return TaskCheckbox(
      style: style,
      task: task,
      checkBoxSize: _checkBoxSize,
      onChanged: _handleCheckToggle,
    );
  }

  void _handleCheckToggle(bool? done) {
    final now = clock.now();
    widget.onUpdateTask(
      done == true ? task.markDone(now) : task.markNotDone(now),
    );
  }

  Widget? _taskDetails(String? details) {
    if (details == null) {
      return null;
    }
    return Text(
      details,
      key: keys.taskItemDetails,
      style: TextStyle(fontSize: 14, color: colors.grayText),
    );
  }

  double get _expandSpacerWidth => widget.childrenCount != null ? 40.0 : 0;

  Widget _expandTaskButton() {
    final toggler = widget.onToggleExpandTask;
    final showExpandButton = (widget.childrenCount ?? 0) > 0 && toggler != null;
    if (showExpandButton) {
      return TaskExpandButton(
        task: task,
        onToggleExpandTask: widget.onToggleExpandTask!,
      );
    }

    return SizedBox(width: _expandSpacerWidth);
  }
}
