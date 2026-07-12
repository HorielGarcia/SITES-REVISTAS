/// Saudação dinâmica baseada na hora local do dispositivo.
String greetingForHour(DateTime now) {
  final int hour = now.hour;
  if (hour >= 5 && hour < 12) return 'Bom dia';
  if (hour >= 12 && hour < 18) return 'Boa tarde';
  return 'Boa noite';
}

String firstName(String? fullName) {
  final String name = (fullName ?? '').trim();
  if (name.isEmpty) return '';
  return name.split(RegExp(r'\s+')).first;
}
