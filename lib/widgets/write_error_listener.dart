import 'dart:async';

import 'package:flutter/material.dart';

import '../services/write_errors.dart';

/// Đặt dưới MaterialApp: hiện SnackBar mỗi khi một thao tác ghi bị lỗi.
class WriteErrorListener extends StatefulWidget {
  const WriteErrorListener({super.key, required this.child});

  final Widget child;

  @override
  State<WriteErrorListener> createState() => _WriteErrorListenerState();
}

class _WriteErrorListenerState extends State<WriteErrorListener> {
  late final StreamSubscription<Object> _sub;

  @override
  void initState() {
    super.initState();
    _sub = WriteErrors.stream.listen((error) {
      if (!mounted) return;
      ScaffoldMessenger.maybeOf(context)
        ?..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(WriteErrors.message(error))));
    });
  }

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
