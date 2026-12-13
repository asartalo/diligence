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

import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../services/diligent/diligent.dart';
import '../../../services/diligent/tasks/task.dart';
import 'breadcrumb.dart';
import 'breadcrumbs.dart';

class TaskBreadcrumbs extends StatefulWidget {
  final Diligent diligent;
  final Task task;
  const new({super.key, required this.diligent, required this.task});

  @override
  State<TaskBreadcrumbs> createState() => _TaskBreadcrumbsState();
}

class _TaskBreadcrumbsState extends State<TaskBreadcrumbs> {
  late List<Task> _ancestors;

  @override
  void initState() {
    super.initState();
    _ancestors = [];
    _getAncestors();
  }

  Future<void> _getAncestors() async {
    final ancestors = await widget.diligent.ancestors(widget.task);
    setState(() {
      _ancestors = ancestors.sublist(1); // Do not include Root task
    });
  }

  @override
  Widget build(BuildContext context) {
    return Breadcrumbs(crumbs: _breadcrumbElements(context));
  }

  List<Breadcrumb> _breadcrumbElements(BuildContext context) {
    return _ancestors
        .map(
          (ancestor) => Breadcrumb(
            ancestor.name,
            onPressed: () {
              context.goNamed(
                'task-detail',
                pathParameters: {'taskId': ancestor.id.toString()},
              );
            },
          ),
        )
        .toList();
  }
}
