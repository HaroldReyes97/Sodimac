const List<String> kSearchSuggestions = [
  'Taladros',
  'Humedad',
  'Cascos',
  'botas de seguridad',
  'tornillos',
];

List<String> filterSuggestions(String query) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty) return const [];
  return kSearchSuggestions
      .where((s) => s.toLowerCase().contains(q))
      .toList(growable: false);
}
