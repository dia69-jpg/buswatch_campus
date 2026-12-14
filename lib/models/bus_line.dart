/// A bus line (table `bus_lines`).
class BusLine {
  final int id;
  final String code; // e.g. "L1"
  final String name; // e.g. "Gare - Centre-Ville - EST Nador"
  final String colorHex; // e.g. "#1E88E5"

  const BusLine({
    required this.id,
    required this.code,
    required this.name,
    required this.colorHex,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'code': code,
      'name': name,
      'color_hex': colorHex,
    };
  }

  factory BusLine.fromMap(Map<String, dynamic> map) {
    return BusLine(
      id: map['id'] as int,
      code: map['code'] as String,
      name: map['name'] as String,
      colorHex: map['color_hex'] as String,
    );
  }
}
