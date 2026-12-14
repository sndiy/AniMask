import 'dart:typed_data';
import 'segmentation_models.dart';

enum SampleDifficulty { easy, medium, hard }

class PetSample {
  final String id;
  final String name;
  final String species; // 'cat' atau 'dog'
  final SampleDifficulty difficulty;
  final String imageAssetPath;
  final String trimapAssetPath;
  final BoundingBoxRect defaultRect;

  const PetSample({
    required this.id,
    required this.name,
    required this.species,
    required this.difficulty,
    required this.imageAssetPath,
    required this.trimapAssetPath,
    required this.defaultRect,
  });
}

class EvaluationMetrics {
  final String sampleId;
  final double iou;
  final double diceScore;
  final double precision;
  final double recall;
  final double pixelAccuracy;
  final int executionTimeMs;
  final int iterations;
  final int maxDimension;
  final Uint8List? errorOverlayPngBytes; // TP=Hijau, FP=Merah, FN=Biru

  const EvaluationMetrics({
    required this.sampleId,
    required this.iou,
    required this.diceScore,
    required this.precision,
    required this.recall,
    required this.pixelAccuracy,
    required this.executionTimeMs,
    required this.iterations,
    required this.maxDimension,
    this.errorOverlayPngBytes,
  });
}

class BatchEvaluationSummary {
  final List<EvaluationMetrics> results;
  final double meanIou;
  final double meanDiceScore;
  final double meanPrecision;
  final double meanRecall;
  final double meanPixelAccuracy;
  final double meanExecutionTimeMs;

  const BatchEvaluationSummary({
    required this.results,
    required this.meanIou,
    required this.meanDiceScore,
    required this.meanPrecision,
    required this.meanRecall,
    required this.meanPixelAccuracy,
    required this.meanExecutionTimeMs,
  });

  factory BatchEvaluationSummary.fromResults(List<EvaluationMetrics> results) {
    if (results.isEmpty) {
      return const BatchEvaluationSummary(
        results: [],
        meanIou: 0.0,
        meanDiceScore: 0.0,
        meanPrecision: 0.0,
        meanRecall: 0.0,
        meanPixelAccuracy: 0.0,
        meanExecutionTimeMs: 0.0,
      );
    }

    final count = results.length;
    double sumIou = 0;
    double sumDice = 0;
    double sumPrecision = 0;
    double sumRecall = 0;
    double sumAccuracy = 0;
    int sumTime = 0;

    for (final item in results) {
      sumIou += item.iou;
      sumDice += item.diceScore;
      sumPrecision += item.precision;
      sumRecall += item.recall;
      sumAccuracy += item.pixelAccuracy;
      sumTime += item.executionTimeMs;
    }

    return BatchEvaluationSummary(
      results: List.unmodifiable(results),
      meanIou: sumIou / count,
      meanDiceScore: sumDice / count,
      meanPrecision: sumPrecision / count,
      meanRecall: sumRecall / count,
      meanPixelAccuracy: sumAccuracy / count,
      meanExecutionTimeMs: sumTime / count,
    );
  }
}
