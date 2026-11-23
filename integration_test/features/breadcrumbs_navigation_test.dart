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

import 'package:diligence/ui/screens/tasks/breadcrumbs.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/dtest/dtest.dart';

Future<void> main() async {
  integrationTest('Breadcrumbs Navigation:', () {
    Future<void> setupTasks(Dtest dtest) async {
      await dtest.setUpInitialTasks([
        const SetupTaskParam('1 Life', parent: 'Life'),
        const SetupTaskParam('2 Life', parent: 'Life'),
        const SetupTaskParam('2a Life', parent: '2 Life'),
        const SetupTaskParam('2b Life', parent: '2 Life'),
      ]);
    }

    testApp(
      'Clicking a breadcrumb points you to the tasks view with the task as root',
      (dtest) async {
        await setupTasks(dtest);
        await dtest.setUpFocusedTasks(['2b Life']);
        await dtest.navigateToFocusScreen();
        final crumb = find.descendant(
          of: find.byType(Breadcrumbs),
          matching: find.text('2 Life'),
        );
        await dtest.tapElement(crumb);
        await dtest.pumpAndSettle();
        final ts = await dtest.assertInTasksScreen();
        ts.expectTaskLayout(['2a Life', '2b Life']);
      },
    );
  });
}
