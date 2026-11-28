/// Huruf pertama menjadi kapital: "sunt aut" -> "Sunt aut".
String capitalize(String text) {
  final trimmed = text.trim();
  if (trimmed.isEmpty) return trimmed;
  return trimmed[0].toUpperCase() + trimmed.substring(1);
}
