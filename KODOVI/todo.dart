class Todo {
  int? id;
  String naslov;
  String opis;
  DateTime vrijemeUnosa;
  DateTime vrijemeZadnjeIzmjene;
  bool isDone;

  Todo({
    required this.id,
    required this.naslov,
    required this.opis,
    required this.vrijemeUnosa,
    required this.vrijemeZadnjeIzmjene,
    required this.isDone,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'naslov': naslov,
      'opis': opis,
      'vrijemeUnosa': vrijemeUnosa.toIso8601String(),
      'vrijemeZadnjeIzmjene': vrijemeZadnjeIzmjene.toIso8601String(),
      'isDone': isDone ? 1 : 0,
    };
  }
}