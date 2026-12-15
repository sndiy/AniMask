import '../models/evaluation_models.dart';
import '../models/segmentation_models.dart';

abstract class EvaluationEngine {
  Future<EvaluationMetrics> evaluateSample({
    required PetSample sample,
    required SegmentationResult prediction,
    required int iterations,
    required int maxDimension,
    bool generateOverlay = true,
  });

  Future<String> exportResultsToCsv(List<EvaluationMetrics> results);
}
