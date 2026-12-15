import '../../domain/contracts/grabcut_engine.dart';
import '../mock_grabcut_engine.dart';

GrabCutEngine createDefaultGrabCutEngine() {
  // TODO(Hari 5): Ganti menjadi OpenCvGrabCutEngine() dari Anggota 1 untuk IO.
  return MockGrabCutEngine();
}
