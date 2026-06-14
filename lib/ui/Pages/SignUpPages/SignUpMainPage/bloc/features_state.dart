part of 'features_bloc.dart';

class FeaturesState {
  bool loading;
  List<dynamic> personalFeatures;
  List<dynamic> businessFeatures;
  FeaturesState({
    this.loading = true,
    this.personalFeatures = const [],
    this.businessFeatures = const [],
  });

  FeaturesState copyWith({
    bool? loading,
    List<dynamic>? personalFeatures,
    List<dynamic>? businessFeatures,
  }) {
    return FeaturesState(
      loading: loading ?? this.loading,
      businessFeatures: businessFeatures ?? this.businessFeatures,
      personalFeatures: personalFeatures ?? this.personalFeatures,
    );
  }
}
