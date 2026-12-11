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

import '../../../services/diligent/focus_queue_manager.dart';
import '../screen_scope.dart';
import 'focus_screen.dart';

class FocusScreenScope extends ScreenScope {
  FocusScreenScope({required super.parent});

  FocusQueueManager get focusQueueManager => parent.focusQueueManager;

  FocusScreen get screen => FocusScreen(
    diligent: diligent,
    clock: clock,
    queueEventStream: focusQueueManager.updateEventStream,
    commonScreen: commonScreenBuilder,
    taskItemBuilder: taskItemBuilder,
  );
}
