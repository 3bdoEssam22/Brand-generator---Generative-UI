class BrandIdentity {
  final String primaryColor;
  final String secondaryColor;
  final String backgroundColor;
  final String fontFamily;
  final double borderRadius;
  final String tagline;

  BrandIdentity({
    required this.primaryColor,
    required this.secondaryColor,
    required this.backgroundColor,
    required this.fontFamily,
    required this.borderRadius,
    required this.tagline,
  });

  factory BrandIdentity.fromJson(Map<String, dynamic> json) {
    return BrandIdentity(
      primaryColor: json['primaryColor'] as String? ?? 'FF5733',
      secondaryColor: json['secondaryColor'] as String? ?? '1A1A24',
      backgroundColor: json['backgroundColor'] as String? ?? 'F4F4F8',
      fontFamily: json['fontFamily'] as String? ?? 'Roboto',
      borderRadius: (json['borderRadius'] as num?)?.toDouble() ?? 8.0,
      tagline: json['tagline'] as String? ?? 'Your Awesome Brand',
    );
  }
}
