import 'dart:async';

/// Deja pasar el primer evento enseguida y, durante [window], junta los
/// siguientes quedándose solo con el último. Evita recalcular listas enteras
/// cientos de veces mientras el escáner guarda canciones por lotes.
Stream<T> throttleLatest<T>(Stream<T> source, Duration window) {
  late StreamController<T> controller;
  StreamSubscription<T>? sub;
  Timer? timer;
  T? pending;
  var hasPending = false;

  void emit(T value) {
    controller.add(value);
    timer = Timer(window, () {
      timer = null;
      if (hasPending) {
        final v = pending as T;
        hasPending = false;
        pending = null;
        emit(v);
      }
    });
  }

  controller = StreamController<T>(
    onListen: () {
      sub = source.listen(
        (v) {
          if (timer == null) {
            emit(v);
          } else {
            pending = v;
            hasPending = true;
          }
        },
        onError: controller.addError,
        onDone: () {
          timer?.cancel();
          if (hasPending) controller.add(pending as T);
          controller.close();
        },
      );
    },
    onPause: () => sub?.pause(),
    onResume: () => sub?.resume(),
    onCancel: () {
      timer?.cancel();
      return sub?.cancel();
    },
  );
  return controller.stream;
}
