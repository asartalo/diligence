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
import '../../utils/i18n.dart';
import 'clock_wrap.dart';
import 'keys.dart' as keys;

class DiligenceAppBar extends StatelessWidget {
  final String title;
  final Clock clock;

  const DiligenceAppBar({super.key, required this.title, required this.clock});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final titleStyle = theme.textTheme.titleLarge!.merge(
      TextStyle(color: theme.textTheme.bodyLarge!.color),
    );

    return AppBar(
      leading: IconButton(
        key: keys.appBarMenuButton,
        icon: Icon(Icons.menu, color: theme.textTheme.bodyLarge!.color),
        onPressed: () {
          Scaffold.of(context).openDrawer();
        },
        tooltip: MaterialLocalizations.of(context).openAppDrawerTooltip,
      ),
      actions: <Widget>[
        Padding(
          padding: const EdgeInsets.only(right: 20.0),
          child: Center(
            child: ClockWrap(
              clock: clock,
              builder: (time) => Text(
                dateFormatWithDay.format(time),
                style: theme.textTheme.bodyMedium,
              ),
            ),
          ),
        ),
      ],
      title: Text(title, style: titleStyle),
      backgroundColor: theme.colorScheme.surface,
      shadowColor: Colors.transparent,
    );
  }
}
