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

import '../../../utils/types.dart';
import 'keys.dart' as keys;
import 'task_menu_item.dart';

class TaskMenuItems {
  const TaskMenuItems();

  TaskMenuItem edit(VoidCallback onPressed) {
    return TaskMenuItem(
      key: keys.taskMenuEdit,
      icon: Icons.edit,
      label: 'Edit',
      onPressed: onPressed,
    );
  }

  TaskMenuItem add(VoidCallback onPressed) {
    return TaskMenuItem(
      key: keys.taskMenuAdd,
      icon: Icons.add,
      label: 'Add Task',
      onPressed: onPressed,
    );
  }

  TaskMenuItem delete(VoidCallback onPressed) {
    return TaskMenuItem(
      key: keys.taskMenuDelete,
      icon: Icons.delete,
      label: 'Delete',
      onPressed: onPressed,
    );
  }

  TaskMenuItem unfocus(VoidCallback onPressed) {
    return TaskMenuItem(
      label: 'Unfocus',
      key: keys.taskMenuUnfocus,
      icon: Icons.visibility_off,
      onPressed: onPressed,
    );
  }

  TaskMenuItem focus(VoidCallback onPressed) {
    return TaskMenuItem(
      label: 'Focus',
      key: keys.taskMenuFocus,
      icon: Icons.visibility,
      onPressed: onPressed,
    );
  }
}
