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

import '../../services/diligent/tasks/tasks.dart';
import '../../utils/clock.dart';
import 'command.dart';
import 'delete_task_command.dart';
import 'focus_task_command.dart';
import 'new_task_command.dart';
import 'unfocus_task_command.dart';
import 'update_task_command.dart';

export 'command.dart';
export 'command_result.dart';
export 'delete_task_command.dart';
export 'focus_task_command.dart';
export 'new_task_command.dart';
export 'unfocus_task_command.dart';
export 'update_task_command.dart';

typedef TaskCommandCallback = void Function(Command command);

class const TaskCommands(final Clock clock, final TaskCommandCallback send) {
  DateTime _now() => clock.now();

  void delete(PersistedTask task) =>
      send(DeleteTaskCommand(task: task, at: _now()));

  void newTask(NewTask task) => send(NewTaskCommand(task: task, at: _now()));

  void update(PersistedTask task) =>
      send(UpdateTaskCommand(at: _now(), task: task));

  void focus(Task task) => send(FocusTaskCommand(at: _now(), task: task));

  void unfocus(Task task) => send(UnfocusTaskCommand(at: _now(), task: task));
}
