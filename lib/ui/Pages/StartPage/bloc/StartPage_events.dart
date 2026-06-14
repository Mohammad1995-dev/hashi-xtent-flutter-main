abstract class StartPageEvents {
  const StartPageEvents();
}

class Animate extends StartPageEvents {
  final double animatePadding;
  Animate(this.animatePadding);
}
