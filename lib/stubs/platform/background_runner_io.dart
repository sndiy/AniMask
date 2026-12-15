import 'dart:isolate';

Future<T> runInBackground<T>(T Function() computation) {
  return Isolate.run(computation);
}
