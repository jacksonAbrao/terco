enum PrayerKind { sinalDaCruz, credo, paiNosso, aveMaria, gloria, ojesus, salveRainha }

class PrayerStep {
  const PrayerStep(this.kind, [this.decade]);

  final PrayerKind kind;

  /// 1–5 nas dezenas; null na introdução e na conclusão.
  final int? decade;
}

List<PrayerStep> buildRosary() => [
      const PrayerStep(PrayerKind.sinalDaCruz),
      const PrayerStep(PrayerKind.credo),
      const PrayerStep(PrayerKind.paiNosso),
      for (var i = 0; i < 3; i++) const PrayerStep(PrayerKind.aveMaria),
      const PrayerStep(PrayerKind.gloria),
      for (var d = 1; d <= 5; d++) ...[
        PrayerStep(PrayerKind.paiNosso, d),
        for (var i = 0; i < 10; i++) PrayerStep(PrayerKind.aveMaria, d),
        PrayerStep(PrayerKind.gloria, d),
        PrayerStep(PrayerKind.ojesus, d),
      ],
      const PrayerStep(PrayerKind.salveRainha),
      const PrayerStep(PrayerKind.sinalDaCruz),
    ];

class RosaryProgress {
  const RosaryProgress({required this.decadesDone, required this.stepsInDecade});

  final int decadesDone;

  /// Passos concluídos desde o último Glória de dezena.
  final int stepsInDecade;
}

/// [stepIndex] = quantos passos já foram concluídos (índice do próximo passo).
RosaryProgress progressAt(int stepIndex) {
  final steps = buildRosary();
  final done = stepIndex.clamp(0, steps.length);
  var decades = 0;
  var lastGloria = -1;
  for (var i = 0; i < done; i++) {
    if (steps[i].kind == PrayerKind.gloria && steps[i].decade != null) {
      decades++;
      lastGloria = i;
    }
  }
  return RosaryProgress(
    decadesDone: decades,
    stepsInDecade: done - (lastGloria + 1),
  );
}
