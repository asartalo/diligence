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

import '../screen_scope.dart';
import 'tasks_screen.dart';

class TasksScreenScope extends ScreenScope {
  final int? rootId;

  TasksScreenScope({required super.parent, this.rootId});

  TasksScreen get screen => TasksScreen(
    // Key helps with go_router behavior because sometimes it would cache screens
    // if different routes is instantiated from the the same Widget class.
    key: Key("task-screen-${rootId ?? 1}"),

    diligent: diligent,
    clock: clock,
    commonScreen: commonScreenBuilder,
    rootId: rootId,
    taskItemBuilder: taskItemBuilder,
  );
}
