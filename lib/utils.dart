import 'dart:collection';

import 'package:flutter/material.dart';

class EvictingQueue<E> with ChangeNotifier {
  static const maxSize = 500;
  final Queue<E> _queue = Queue<E>();

  void add(E item) {
    _queue.add(item);
    notifyListeners();
    while (_queue.length > maxSize) {
      _queue.removeFirst();
    }
  }

  E removeFirst() => _queue.removeFirst();
  E get first => _queue.first;
  E get last => _queue.last;
  int get length => _queue.length;
  bool get isEmpty => _queue.isEmpty;
  bool get isNotEmpty => _queue.isNotEmpty;

  Iterable<E> get items => _queue;

  void clear() => _queue.clear();
}
