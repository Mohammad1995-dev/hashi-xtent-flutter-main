class StartPageStates {
  double animatePadding;
  StartPageStates({this.animatePadding = 0});

  StartPageStates copyWith({
    double? animatePadding,
  }) {
    return StartPageStates(
      animatePadding: animatePadding ?? this.animatePadding,
    );
  }
}
