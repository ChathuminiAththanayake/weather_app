

import 'package:weather_app/models/condition.dart';

class CurrentWeather {
  String name;
  double temp;
 Condition condition;

  CurrentWeather({ required this.name, required this.temp, required this.condition});

  factory CurrentWeather.fromJson(Map<String, dynamic> json) {
    return CurrentWeather(
      name: json['location']['name'],
      temp: json['current']['temp_c'].toDouble(),
      condition: Condition.fromJson(json['current']['condition']),
        
    );
  }

}

