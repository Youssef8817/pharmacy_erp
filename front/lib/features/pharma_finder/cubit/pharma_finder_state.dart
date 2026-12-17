import 'package:equatable/equatable.dart';
import 'package:front/features/pharma_finder/data/models/pharma_finder_models.dart';

enum InsightsStatus { initial, loading, loaded, error }

class PharmaFinderState extends Equatable {
  final InsightsStatus status;
  final SearchInsightsResponse? response;
  final String? error;

  const PharmaFinderState({
    this.status = InsightsStatus.initial,
    this.response,
    this.error,
  });

  @override
  List<Object?> get props => [status, response, error];
}
