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

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart' as flloc;

import 'app_observer.dart';
import 'di/app_state_scope.dart';
import 'diligence_config.dart';
import 'diligence_container.dart';
import 'ui/diligence_theme.dart';
import 'utils/uuidv4.dart';

final diligenceTheme = DiligenceTheme.createThemeData();

class DiligenceApp extends StatefulWidget {
  final DiligenceContainer container;

  const DiligenceApp(this.container, {super.key});

  @override
  State<DiligenceApp> createState() => _DiligenceAppState();
}

class _DiligenceAppState extends State<DiligenceApp> {
  late DiligenceContainer _container;
  late Key _key;
  late GoRouter _router;

  AppStateScope get di => _container.di;

  @override
  void initState() {
    super.initState();
    _key = Key(uuidv4());
    _container = widget.container;
    _router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          name: 'home',
          path: '/',
          builder: (context, state) => di.homeScreenBuilder(context, state),
        ),
        GoRoute(
          name: 'tasks',
          path: '/tasks',
          builder: (context, state) => di.tasksScreenBuilder(context, state),
          routes: [
            GoRoute(
              name: 'task-detail',
              path: ':taskId',
              builder: (context, state) =>
                  di.tasksScreenBuilder(context, state),
            ),
          ],
        ),
        GoRoute(
          name: 'focus',
          path: '/focus',
          builder: (context, state) => di.focusScreenBuilder(context, state),
        ),
        GoRoute(
          name: 'review',
          path: '/review',
          builder: (context, state) => di.reviewScreenBuilder(context, state),
        ),
        GoRoute(
          name: 'settings',
          path: '/settings',
          builder: (context, state) =>
              di.settingsScreenBuilder(updateConfigHandler, context, state),
        ),
      ],
    );
  }

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    final loggerFactory = _container.di.loggerFactoryFunc;
    return AppObserver(
      key: _key,
      logger: loggerFactory('AppObserver'),
      child: MaterialApp.router(
        title: 'Diligence',
        theme: diligenceTheme,
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          flloc.GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [
          Locale('en'), // English
        ],
        routerConfig: _router,
      ),
    );
  }

  Future<void> updateConfigHandler(DiligenceConfig config) {
    return _container.updateConfig(config, () async {
      final newContainer = await _container.reloadContainer();
      setState(() {
        _container = newContainer;
        _key = Key(uuidv4());
      });
    });
  }
}
