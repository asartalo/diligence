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

import '../../utils/clock.dart';
import './app_bar.dart';
import 'diligence_drawer.dart';
import 'notice_area.dart';

typedef CommonScreenBuilder =
    CommonScreen Function({
      Key? key,
      required String title,
      required Widget child,
      Widget? floatingActionButton,
    });

class CommonScreen extends StatelessWidget {
  final Widget child;
  final String title;
  final Clock clock;
  final Widget? floatingActionButton;
  final DiligenceDrawer drawer;
  final NoticeArea noticeArea;

  const CommonScreen({
    super.key,
    required this.title,
    required this.child,
    required this.drawer,
    required this.noticeArea,
    this.floatingActionButton,
    required this.clock,
  });

  static CommonScreenBuilder builder({
    required DiligenceDrawer drawer,
    required NoticeArea noticeArea,
    required Clock clock,
  }) {
    return ({
      Key? key,
      required String title,
      required Widget child,
      Widget? floatingActionButton,
    }) => CommonScreen(
      key: key,
      clock: clock,
      title: title,
      floatingActionButton: floatingActionButton,
      drawer: drawer,
      noticeArea: noticeArea,
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(56),
        child: Hero(
          tag: 'appbar',
          child: DiligenceAppBar(title: title, clock: clock),
        ),
      ),
      backgroundColor: theme.colorScheme.surface,
      body: Builder(
        builder: (context) {
          return Stack(children: [child, noticeArea]);
        },
      ),
      floatingActionButton: floatingActionButton,
      drawer: Builder(builder: (_) => drawer),
    );
  }
}
