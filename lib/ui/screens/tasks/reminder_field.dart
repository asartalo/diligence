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

import 'package:date_field/date_field.dart';
import 'package:material_ui/material_ui.dart';

import '../../../services/diligent/reminders/reminders.dart';
import '../../../services/diligent/tasks/task.dart';
import '../../../utils/clock.dart';
import 'keys.dart' as keys;

typedef AddReminderCallback = void Function(Reminder reminder);

class ReminderField extends StatefulWidget {
  final AddReminderCallback onAddReminder;
  final Task task;
  final Clock clock;
  const ReminderField({
    super.key,
    required this.onAddReminder,
    required this.task,
    required this.clock,
  });

  @override
  State<ReminderField> createState() => _ReminderFieldState();
}

class _ReminderFieldState extends State<ReminderField> {
  late Reminder? _reminder;
  late DateTime _now;
  late DateTime _tomorrow;

  @override
  void initState() {
    super.initState();
    _now = widget.clock.now();
    _tomorrow = _now.add(const Duration(days: 1));
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: DateTimeFormField(
            key: keys.reminderDateField,
            decoration: const InputDecoration(
              labelText: 'Set a Reminder',
              hintText: 'Select a date and time',
            ),
            firstDate: _now,
            initialPickerDateTime: _tomorrow,
            onChanged: (remindAt) {
              if (remindAt == null) {
                return;
              }
              setState(() {
                _reminder = Reminder(
                  remindAt: remindAt,
                  taskId: widget.task.id,
                );
              });
            },
          ),
        ),
        const SizedBox(width: 10.0),
        IconButton(
          key: keys.reminderAddButton,
          onPressed: () {
            if (_reminder is Reminder) {
              widget.onAddReminder(_reminder!);
            }
          },
          icon: const Icon(Icons.check),
        ),
      ],
    );
  }
}
