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
import 'package:flutter_markdown/flutter_markdown.dart';

import '../../../services/review_data_service.dart';
import '../../../utils/async_data_widget.dart';
import '../../../utils/clock.dart';
import '../../components/common_screen.dart';
import '../../components/data/easy_pie_chart.dart';
import '../../components/easy_card.dart';
import '../../components/typography/data_title.dart';
import '../../components/typography/page_title.dart';
import '../../layout/gutter.dart';
import '../../layout/padded_section.dart';
import 'main_summary_section.dart';

class ReviewScreen extends StatelessWidget {
  final String title;
  final CommonScreenBuilder commonScreen;
  final ReviewDataService dataService;
  final Clock clock;

  const ReviewScreen({
    required this.title,
    required this.commonScreen,
    required this.dataService,
    required this.clock,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return commonScreen(
      title: 'Review',
      child: AsyncDataWidget(
        future: dataService.getSummaryData(clock.now()),
        whileWaiting: renderSpinner,
        success: (summaryData) => renderContents(context, summaryData),
        failure: renderException,
      ),
    );
  }

  Widget renderSpinner() {
    return const Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [Center(child: CircularProgressIndicator.adaptive())],
    );
  }

  Widget renderException(Exception exception) {
    return Container(
      margin: const EdgeInsets.all(16),
      child: Center(
        child: Column(
          children: [PageTitle('Error'), Text(exception.toString())],
        ),
      ),
    );
  }

  Widget renderContents(BuildContext context, ReviewSummaryData summaryData) {
    final theme = Theme.of(context);

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10.0, 0, 10.0, 10.0),
        child: Column(
          children: [
            const PageTitle('Today’s Summary'),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: withGutter([
                Expanded(flex: 6, child: _main(summaryData, theme)),
                Expanded(flex: 4, child: _aside(summaryData)),
              ], 10.0),
            ),
          ],
        ),
      ),
    );
  }

  Widget _main(ReviewSummaryData summaryData, ThemeData _) {
    return Column(
      children: withGutter([
        MainSummarySection(summaryData: summaryData),
        EasyCard(
          children: [
            const DataTitle('Notes'),
            const PaddedSection(
              child: MarkdownBody(data: '# Foo', key: Key('txtDayLogNotes')),
            ),
            const PaddedSection(
              child: TextField(
                key: Key('fieldDayLogNotes'),
                minLines: 2,
                maxLines: null,
              ),
            ),
            PaddedSection(
              child: TextButton(
                key: const Key('btnSaveLog'),
                onPressed: () {
                  // ignore: avoid_print
                  print('TODO');
                },
                child: const Text('Save Log'),
              ),
            ),
          ],
        ),
      ], 10.0),
    );
  }

  Widget _aside(ReviewSummaryData _) {
    final tasks = [
      'Rough design 45mins',
      'My goal is to find inspiration, how to layout statistics and journal',
      'Let us call it Daily Notes',
      'Model and what the structure should be',
      'Write DB migration',
    ];

    return EasyCard(
      align: EasyCard.alignLeft,
      children: [
        const DataTitle('Completed Tasks'),
        const SizedBox(
          height: 300,
          width: 600,
          child: Center(
            child: EasyPieChart({
              'Life Goals': 8,
              'Work': 13,
              'Projects': 17,
              'Distractions': 31,
            }, radius: 120),
          ),
        ),
        const SizedBox(height: 20.0),
        Column(children: _completedTasks(tasks)),
      ],
    );
  }

  List<Widget> _completedTasks(List<String> tasks) {
    return tasks
        .map(
          (String name) =>
              ListTile(title: Text(name), leading: const Icon(Icons.check)),
        )
        .toList();
  }
}
