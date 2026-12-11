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

import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../../models/commands/commands.dart';
import '../../../services/diligent/tasks/tasks.dart';
import '../../../services/diligent/diligent.dart';
import '../../../services/diligent/diligent_commander.dart';
import '../../../services/diligent/focus_queue_manager.dart';
import '../../../utils/clock.dart';
import '../../components/common_screen.dart';
import '../../components/reveal_on_hover.dart';
import '../tasks/task_dialog.dart';
import '../tasks/task_item.dart';
import 'focus_queue.dart';

class FocusScreen extends StatefulWidget {
  final Diligent diligent;
  final DiligentCommander commander;
  final Clock clock;
  final TaskItemBuilder taskItemBuilder;
  final Stream<FocusQueueEvent> queueEventStream;
  final CommonScreenBuilder commonScreen;

  FocusScreen({
    super.key,
    required this.diligent,
    required this.clock,
    required this.queueEventStream,
    required this.taskItemBuilder,
    required this.commonScreen,
  }) : commander = DiligentCommander(diligent);

  @override
  State<FocusScreen> createState() => _FocusScreenState();
}

const wideScreenInsets = EdgeInsets.fromLTRB(64.0, 48.0, 64.0, 0.0);
const narrowScreenInsets = EdgeInsets.fromLTRB(0.0, 32.0, 00, 0.0);

class _FocusScreenState extends State<FocusScreen> {
  late TaskList _queue;
  late int _queueSize;
  late int _limit;
  late StreamSubscription<FocusQueueEvent> _updateStreamSubscription;

  Diligent get diligent => widget.diligent;
  Clock get clock => widget.clock;
  TaskItemBuilder get taskItemBuilder => widget.taskItemBuilder;
  Stream<FocusQueueEvent> get updateStream => widget.queueEventStream;

  @override
  void initState() {
    super.initState();
    _queue = [];
    _queueSize = 0;
    _limit = 5;
    _updateStreamSubscription = updateStream.listen(_streamListener);
  }

  void _streamListener(FocusQueueEvent e) {
    updateTasks();
  }

  @override
  void dispose() {
    _updateStreamSubscription.cancel();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    updateTasks();
  }

  @override
  void setState(VoidCallback fn) {
    if (mounted) {
      super.setState(fn);
    }
  }

  void updateQueue(TaskList queue, int queueSize) {
    setState(() {
      _queue = queue;
      _queueSize = queueSize;
    });
  }

  Future<void> updateTasks() async {
    final queue = await diligent.focusQueue(limit: _limit);
    final queueSize = await diligent.getFocusedCount();
    updateQueue(queue, queueSize);
  }

  bool get hasTasks {
    return _queue.isNotEmpty;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wideScreen = constraints.minWidth > 800;
        return widget.commonScreen(
          title: 'Focus',
          child: Align(
            alignment: hasTasks ? Alignment.topCenter : Alignment.center,
            child: SingleChildScrollView(
              child: Container(
                margin: wideScreen ? wideScreenInsets : narrowScreenInsets,
                child: hasTasks ? withItemsAvailable() : withNoItemsAvailable(),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget withItemsAvailable() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        FocusQueue(
          queue: _queue,
          taskItemBuilder: taskItemBuilder,
          onReorderQueue: _handleReorderQueue,
          onRequestTask: _handleRequestTask,
          onUpdateTask: _handleUpdateTask,
          onCommand: _handleCommand,
          getAncestors: _getAncestors,
        ),
        _moreSection(),
      ],
    );
  }

  Widget withNoItemsAvailable() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const Text('You’re all caught up!', style: TextStyle(fontSize: 24.0)),
        const Text('Or are you?', style: TextStyle(fontSize: 16.0)),
      ],
    );
  }

  Future<void> _handleReorderQueue(int oldIndex, int newIndex) async {
    final task = _queue.removeAt(oldIndex);
    setState(() {
      _queue.insert(max(0, newIndex), task);
    });
    await diligent.reprioritizeInFocusQueue(task, newIndex);
  }

  Future<void> _handleRequestTask(Task task, int index) async {
    final pack = await diligent.getTaskPackById(task.id);
    if (!context.mounted) return;
    // ignore: use_build_context_synchronously
    final command = await TaskDialog.open(context, pack: pack!, clock: clock);
    if (command is Command) {
      await _handleCommand(command, index);
    }
  }

  Future<void> _handleUpdateTask(Task task, int index) async {
    setState(() {
      _queue[index] = task;
    });
    await diligent.updateTask(task);
  }

  Future<void> _handleCommand(Command command, int _) async {
    await widget.commander.handle(command);
  }

  Future<List<Task>> _getAncestors(Task task) {
    return diligent.ancestors(task);
  }

  Widget _moreSection() {
    return _queueSize > 5 ? _moreButton() : const SizedBox.shrink();
  }

  Widget _moreButton() {
    if (_limit >= _queueSize) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: const EdgeInsets.only(top: 16.0),
      child: RevealOnHover(
        child: TextButton(
          onPressed: () {
            _toggleLimit();
          },
          child: Text(_limit == 0 ? 'Show Less' : 'Show More'),
        ),
      ),
    );
  }

  Future<void> _toggleLimit() async {
    setState(() {
      _limit = _limit == 0 ? 5 : 0;
    });
    await updateTasks();
  }
}
