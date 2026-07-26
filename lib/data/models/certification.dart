/// Certificação exibida no perfil do prestador (nome, emissor e ano).
class Certification {
  final String name;
  final String issuer;
  final int year;

  const Certification({
    required this.name,
    required this.issuer,
    required this.year,
  });

  Map<String, dynamic> toJson() => {'name': name, 'issuer': issuer, 'year': year};

  factory Certification.fromJson(Map<String, dynamic> json) => Certification(
        name: json['name'] as String? ?? '',
        issuer: json['issuer'] as String? ?? '',
        year: (json['year'] as num?)?.toInt() ?? DateTime.now().year,
      );
}
