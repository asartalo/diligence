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

import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../../models/commands/commands.dart';
import '../../../services/diligent/tasks/tasks.dart';
import '../../../services/diligent/reminders/reminder_list.dart';
import '../../../models/task_pack.dart';
import '../../../services/diligent/diligent.dart';
import '../../../services/diligent/diligent_commander.dart';
import '../../../utils/clock.dart';
import '../../components/common_screen.dart';
import 'keys.dart' as keys;
import 'task_dialog.dart';
import 'task_item.dart';
import 'task_item_style.dart';
import 'task_tree.dart';

class TasksScreen extends StatefulWidget {
  final Diligent diligent;
  final DiligentCommander commander;
  final Clock clock;
  final TaskItemBuilder taskItemBuilder;
  final int? rootId;
  final CommonScreenBuilder commonScreen;

  TasksScreen({
    super.key,
    required this.diligent,
    required this.clock,
    required this.commonScreen,
    required this.taskItemBuilder,
    this.rootId,
  }) : commander = DiligentCommander(diligent);

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  late TaskNodeList _taskNodes;
  Task? _localRoot;

  Diligent get diligent => widget.diligent;
  Clock get clock => widget.clock;
  TaskItemBuilder get taskItemBuilder => widget.taskItemBuilder;

  @override
  void initState() {
    super.initState();
    _taskNodes = [];
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    populateTasks();
  }

  @override
  void setState(VoidCallback fn) {
    if (mounted) {
      super.setState(fn);
    }
  }

  Future<void> populateTasks() async {
    final localRoot = await diligent.findTask(widget.rootId ?? 1);
    // TODO: Find a way to guarantee root task is always present.
    if (localRoot == null) {
      throw Exception('Root task not found');
    }
    print(localRoot.name);
    final tasks = await diligent.expandedDescendantsTree(localRoot);
    updateTasks(tasks, root: localRoot);
  }

  void updateTasks(TaskNodeList taskNodes, {Task? root}) {
    setState(() {
      _taskNodes = taskNodes;
      if (root != null) {
        _localRoot = root;
      }
    });
  }

  Future<void> updateTaskTree({Task? root}) async {
    final theRoot = root ?? _localRoot;
    if (theRoot == null) {
      return;
    }
    updateTasks(await diligent.expandedDescendantsTree(theRoot), root: root);
  }

  @override
  Widget build(BuildContext context) {
    return widget.commonScreen(
      title: 'Tasks',
      floatingActionButton: FloatingActionButton(
        key: keys.addTaskFloatingButton,
        onPressed: () {
          _handleAddTaskFloatingButtonPressed();
        },
        tooltip: 'Add Task',
        child: const Icon(Icons.add),
      ),
      child: Column(
        children: [
          ?_localRootItem(context),
          Expanded(
            child: TaskTree(
              taskItemBuilder: taskItemBuilder,
              taskNodes: _taskNodes,
              onUpdateTask: _handleUpdateTask,
              onReorder: _handleReorder,
              onRequestTask: _handleRequestTask,
              onToggleExpandTask: _handleToggleExpandTask,
              onCommand: (command, _) => _handleCommand(command),
            ),
          ),
        ],
      ),
    );
  }

  Widget? _localRootItem(BuildContext context) {
    final localRoot = _localRoot;
    if (localRoot == null) {
      return null;
    }

    if (localRoot.id != 1) {
      final theme = Theme.of(context);
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          taskItemBuilder(
            task: localRoot,
            onCommand: (command) {
              _handleCommand(command);
            },
            onRequestTask: (task) {
              _handleRequestTask(task, 0);
            },
            onUpdateTask: (task) {
              _handleUpdateRootTask(task);
            },
            showAncestry: true,
            style: focus1stTaskItemStyle,
          ),
          Divider(color: theme.disabledColor),
        ],
      );
    }

    return null;
  }

  Future<void> _handleUpdateRootTask(Task task) async {
    setState(() {
      _localRoot = task;
    });
    await diligent.updateTask(task);
    await updateTaskTree();
  }

  Future<void> _handleAddTaskFloatingButtonPressed() async {
    final pack = TaskPack(
      diligent.newTask(parent: _localRoot),
      reminders: ReminderList([]),
    );
    final command = await TaskDialog.open(context, pack: pack, clock: clock);
    if (command is Command) await _handleCommand(command);
  }

  Future<void> _handleToggleExpandTask(Task task, int _) async {
    await _expandTask(task, expanded: !task.expanded);
    await updateTaskTree();
  }

  Future<void> _handleRequestTask(Task task, int _) async {
    final pack = task is NewTask
        ? TaskPack(task, reminders: ReminderList([]))
        : await diligent.getTaskPackById(task.id);
    if (pack == null) {
      throw AssertionError(
        '_handleRequest() unexpected missing task pack for ${task.uid}',
      );
    }
    if (!context.mounted) return;
    // ignore: use_build_context_synchronously
    final command = await TaskDialog.open(context, pack: pack, clock: clock);
    if (command is Command) {
      await _handleCommand(command);
    }
  }

  Future<void> _handleCommand(Command command) async {
    final result = await widget.commander.handle(command);
    if (result is Success) {
      if (command is NewTaskCommand) {
        await _expandParent(command.payload);
      }
      await updateTaskTree();
    }
  }

  Future<void> _handleUpdateTask(Task task, int index) async {
    setState(() {
      _taskNodes[index] = _taskNodes[index].updateTask(task);
    });
    await diligent.updateTask(task);
    await updateTaskTree();
  }

  Future<void> _expandTask(Task task, {bool expanded = true}) async {
    await diligent.updateTask(
      task.copyWith(expanded: expanded, now: clock.now()),
    );
  }

  Future<void> _expandParent(Task task) async {
    final parentId = task.parentId;
    if (parentId is int) {
      final parent = await diligent.findTask(parentId);
      final expanded = parent?.expanded ?? false;
      if (!expanded && parent != null) {
        await _expandTask(parent);
      }
    }
  }

  Future<void> _handleReorder(int oldIndex, int newIndex) async {
    late int? parentId;
    late int position;
    var referenceNode = _taskNodes[newIndex];
    final taskNode = _taskNodes[oldIndex];
    position = referenceNode.position;
    parentId = referenceNode.task.parentId;

    // Getting the reference node becomes trickier going down when the parent is
    // different. Basically we have to account that the reference node is probably
    // higher than where we actually want our position to be.
    if (parentId != taskNode.task.parentId && oldIndex < newIndex) {
      position += 1;
      if (newIndex < _taskNodes.length - 1) {
        final ahead = _taskNodes[newIndex + 1];
        if (referenceNode.level < ahead.level) {
          parentId = ahead.task.parentId;
        }
        position = ahead.position;
      }
    }
    _taskNodes.removeAt(oldIndex);
    setState(() {
      // Let's move the element inline so we don't see a flicker
      _taskNodes.insert(max(0, newIndex), taskNode);
    });

    if (parentId != null) {
      final parent = await diligent.findTask(parentId);
      await diligent.moveTask(taskNode.task, position, parent: parent);
      updateTaskTree();
    }
  }
}
