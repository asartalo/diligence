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

import '../../di/app_state_scope.dart';
import '../../diligence_config.dart';
import '../../services/diligent/diligent.dart';
import '../../services/notices/notice_queue.dart';
import '../../utils/clock.dart';
import '../components/common_screen.dart';
import '../components/diligence_drawer.dart';
import '../components/notice_area.dart';
import 'tasks/task_item.dart';

abstract class ScreenScope {
  final AppStateScope parent;

  Clock get clock => parent.clock;

  DiligenceConfig get config => parent.config;

  NoticeQueue get noticeQueue => parent.noticeQueue;

  Diligent get diligent => parent.diligent;

  ScreenScope({required this.parent});

  DiligenceDrawer? _diligenceDrawer;
  DiligenceDrawer get diligenceDrawer =>
      _diligenceDrawer ??= DiligenceDrawer(config: config);

  NoticeArea? _noticeArea;
  NoticeArea get noticeArea =>
      _noticeArea ??= NoticeArea(noticeQueue: noticeQueue);

  CommonScreenBuilder get commonScreenBuilder => CommonScreen.builder(
    noticeArea: noticeArea,
    drawer: diligenceDrawer,
    clock: clock,
  );

  TaskItemBuilder get taskItemBuilder =>
      TaskItem.builder(clock: clock, diligent: diligent);
}
