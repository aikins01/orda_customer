class Country {
  final String name;
  final String code;
  final String dialCode;
  final String flag;

  const Country({
    required this.name,
    required this.code,
    required this.dialCode,
    required this.flag,
  });

  static String getFlagEmoji(String countryCode) {
    final flag = countryCode.toUpperCase().replaceAllMapped(
          RegExp(r'[A-Z]'),
          (match) =>
              String.fromCharCode(127397 + match.group(0)!.codeUnitAt(0)),
        );
    return flag;
  }

  static const List<Country> all = [
    Country(
      name: 'Ghana', 
      code: 'GH', 
      dialCode: '233', 
      flag: '\u{1F1EC}\u{1F1ED}'
    ),
  ];
}