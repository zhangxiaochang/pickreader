import 'dart:async';

/// Cancellation token for translation streams. Replaces the old LangChain runner.
class TranslateCancelToken {
  bool _cancelled = false;
  final _done = Completer<void>();

  bool get isCancelled => _cancelled;

  Future<void> get whenCancelled => _done.future;

  Future<void> cancel() async {
    if (_cancelled) return;
    _cancelled = true;
    if (!_done.isCompleted) _done.complete();
  }
}
