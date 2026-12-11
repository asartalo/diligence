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

typedef WidgetFunc = Widget Function();
typedef DataWidgetFunc<T> = Widget Function(T data);
typedef ExceptionWidgetFunc<T extends Exception> = Widget Function(T exception);

class AsyncDataWidget<T> extends StatelessWidget {
  final Future<T> future;
  final WidgetFunc whileWaiting;
  final DataWidgetFunc<T> success;
  final ExceptionWidgetFunc failure;

  const AsyncDataWidget({
    super.key,
    required this.future,
    required this.whileWaiting,
    required this.success,
    required this.failure,
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          return success(snapshot.data as T);
        }
        if (snapshot.hasError) {
          if (snapshot.error is Exception) {
            return failure(snapshot.error as Exception);
          }
          return failure(
            Exception("Unknown error: ${snapshot.error.toString()}"),
          );
        }
        return whileWaiting();
      },
    );
  }
}

// class _AsyncDataWidgetState<T> extends State<AsyncDataWidget<T>> {
//   late WidgetFunc widgetToShow;

//   @override
//   void initState() {
//     super.initState();
//     widgetToShow = widget.whileWaiting;
//     (() async {
//       late T data;
//       try {
//         data = await widget.future;
//       } on Exception catch (e) {
//         setState(() {
//           widgetToShow = () => widget.failure(e);
//         });
//         return;
//       }
//       setState(() {
//         widget.success(data);
//       });
//     })();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return widgetToShow();
//   }
// }
