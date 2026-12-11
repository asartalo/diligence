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

import '../../../diligence_config.dart';
import '../screen_scope.dart';
import 'settings_screen.dart';

typedef UpdateConfigHandler = Future<void> Function(DiligenceConfig config);

class SettingsScreenScope extends ScreenScope {
  final UpdateConfigHandler onUpdateConfig;

  SettingsScreenScope({required super.parent, required this.onUpdateConfig});

  SettingsScreen get screen => SettingsScreen(
    platform: parent.platform,
    config: config,
    onUpdateConfig: onUpdateConfig,
    logger: parent.loggerFactoryFunc('SettingsScreen'),
    configManager: parent.configManager,
    commonScreen: commonScreenBuilder,
  );
}
