import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:rembo/consts.dart';
import 'package:rembo/utils.dart';

class Worker {
  bool _closed = false;

  Process? _process;
  final messageQueue = EvictingQueue<String>();

  final void Function()? onClose;

  Worker(Future<Process> Function() worker, {this.onClose}) {
    _spawn(worker);
  }

  void _spawn(Future<Process> Function() worker) async {
    try {
      final process = await worker();
      _process = process;
      for (var pipe in [_process?.stdout, _process?.stderr]) {
        pipe?.listen(
          (event) {
            messageQueue.add(
              AsciiDecoder().convert(event).replaceAll(ansiEscapeRegex, ''),
            );
          },
        );
      }
    } on Object {
      rethrow;
    }
  }

  Future<void> close() async {
    if (!_closed) {
      if (_process != null) {
        _process!.kill();
      }
      (onClose ?? () {})();
      _closed = true;
    }
  }
}
