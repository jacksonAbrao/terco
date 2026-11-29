enum MysteryType {
  gozosos(['A Anunciação', 'A Visitação', 'O Nascimento de Jesus', 'A Apresentação de Jesus no Templo', 'O Encontro de Jesus no Templo']),
  dolorosos(['A Agonia de Jesus no Horto', 'A Flagelação', 'A Coroação de Espinhos', 'Jesus carrega a Cruz', 'A Crucifixão e Morte de Jesus']),
  gloriosos(['A Ressurreição', 'A Ascensão', 'A Vinda do Espírito Santo', 'A Assunção de Nossa Senhora', 'A Coroação de Nossa Senhora']),
  luminosos(['O Batismo de Jesus', 'As Bodas de Caná', 'O Anúncio do Reino de Deus', 'A Transfiguração', 'A Instituição da Eucaristia']);

  const MysteryType(this.titles);

  final List<String> titles;
}

/// 1 = segunda … 7 = domingo.
MysteryType mysteryForWeekday(int weekday) {
  switch (weekday) {
    case DateTime.monday:
    case DateTime.saturday:
      return MysteryType.gozosos;
    case DateTime.tuesday:
    case DateTime.friday:
      return MysteryType.dolorosos;
    case DateTime.wednesday:
    case DateTime.sunday:
      return MysteryType.gloriosos;
    case DateTime.thursday:
      return MysteryType.luminosos;
  }
  throw ArgumentError.value(weekday, 'weekday', 'deve estar entre 1 e 7');
}
