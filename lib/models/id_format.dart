class IdFormat {
  final String name;
  final String description;
  final double widthMm;
  final double heightMm;
  final String flag;
  final int printCount;

  const IdFormat({
    required this.name,
    required this.description,
    required this.widthMm,
    required this.heightMm,
    this.flag = '',
    this.printCount = 6,
  });

  double get aspectRatio => widthMm / heightMm;
}

const List<IdFormat> kIdFormats = [
  IdFormat(name: 'Passport',          description: '35 × 45 mm', widthMm: 35, heightMm: 45, flag: '🌍', printCount: 8),
  IdFormat(name: 'US Visa',           description: '50 × 50 mm', widthMm: 50, heightMm: 50, flag: '🇺🇸', printCount: 6),
  IdFormat(name: 'UK Passport',       description: '35 × 45 mm', widthMm: 35, heightMm: 45, flag: '🇬🇧', printCount: 8),
  IdFormat(name: 'Schengen Visa',     description: '35 × 45 mm', widthMm: 35, heightMm: 45, flag: '🇪🇺', printCount: 8),
  IdFormat(name: 'India Passport',    description: '35 × 45 mm', widthMm: 35, heightMm: 45, flag: '🇮🇳', printCount: 8),
  IdFormat(name: 'Japan Visa',        description: '45 × 45 mm', widthMm: 45, heightMm: 45, flag: '🇯🇵', printCount: 6),
  IdFormat(name: 'Canada Visa',       description: '50 × 70 mm', widthMm: 50, heightMm: 70, flag: '🇨🇦', printCount: 4),
  IdFormat(name: 'Driver\'s License', description: '35 × 45 mm', widthMm: 35, heightMm: 45, flag: '🪪',  printCount: 8),
  IdFormat(name: 'LinkedIn / CV',     description: '400 × 400 px',widthMm: 40, heightMm: 40, flag: '💼', printCount: 6),
  IdFormat(name: 'ID Card',           description: '30 × 40 mm', widthMm: 30, heightMm: 40, flag: '🪪',  printCount: 10),
];
