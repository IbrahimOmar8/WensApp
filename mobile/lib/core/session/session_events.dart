import 'dart:async';

/// Lets the network layer tell the auth feature that the token is no longer valid,
/// without the two depending on each other.
class SessionEvents {
  final _controller = StreamController<void>.broadcast();

  Stream<void> get onExpired => _controller.stream;

  void expire() => _controller.add(null);

  void dispose() => _controller.close();
}
