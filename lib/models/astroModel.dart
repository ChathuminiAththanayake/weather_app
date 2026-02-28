class Astromodel {
  String sunrise;
  String sunset;

  Astromodel({
    required this.sunrise,
    required this.sunset,
  });

  factory Astromodel.fromJson(Map<String,dynamic> json) {
    return Astromodel(
      sunrise: json['sunrise'] as String,
      sunset: json['sunset'] as String,
    );
  }
} 