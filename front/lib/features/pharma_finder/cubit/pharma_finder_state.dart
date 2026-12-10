import 'package:equatable/equatable.dart';
import 'package:front/features/pharma_finder/data/models/pharma_finder_models.dart';

abstract class PharmaFinderState extends Equatable {
  const PharmaFinderState();

  @override
  List<Object?> get props => [];
}

class PharmaFinderInitial extends PharmaFinderState {}

class PharmaFinderLoading extends PharmaFinderState {}

class SearchInsightsLoaded extends PharmaFinderState {
  final SearchInsightsResponse response;

  const SearchInsightsLoaded(this.response);

  @override
  List<Object?> get props => [response];
}

class OnboardLoaded extends PharmaFinderState {
  final OnboardResponse response;

  const OnboardLoaded(this.response);

  @override
  List<Object?> get props => [response];
}

class PharmaFinderError extends PharmaFinderState {
  final String message;

  const PharmaFinderError(this.message);

  @override
  List<Object?> get props => [message];
}