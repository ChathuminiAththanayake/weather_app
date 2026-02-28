import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:logger/logger.dart';
import 'package:weather_app/models/astroModel.dart';
import 'package:weather_app/models/current_weather.dart';
import 'package:weather_app/models/hourly_weather.dart';
import 'package:weather_app/models/prediction_model.dart';

class WeatherServices {
  String apiKey = 'key=8043c300b3df461ea25135010251207';

  Future<CurrentWeather?> getCurrentWeather(String query) async {
    final endpoint =
        'http://api.weatherapi.com/v1/current.json?$apiKey&q=$query';

    final response = await http.get(Uri.parse(endpoint));
    if (response.statusCode == 200) {
      Map<String, dynamic> body = jsonDecode(response.body);
      CurrentWeather currentWeather = CurrentWeather.fromJson(body);
      return currentWeather;
    } else {
      Logger().e(response.statusCode);
      return null;
    }
  }

 Future<List<PredictionModel>> getAutoCompleteResult(String text) async {
  final endpoint = 'http://api.weatherapi.com/v1/search.json?$apiKey&q=$text';

  final response = await http.get(Uri.parse(endpoint));
  if (response.statusCode == 200) {
    List<dynamic> result = jsonDecode(response.body);
    List<PredictionModel> predictions =
        result.map((data) => PredictionModel.fromJson(data)).toList();
    return predictions;
  } else {
    Logger().e(response.statusCode);
    return [];
  }
}

Future<List<HourlyWeather>>getHourlyWeather(String query) async {
  final endpoint =
      'http://api.weatherapi.com/v1/forecast.json?$apiKey&q=$query&q=$query&days=2&aqi=no&alerts=no';

      try{
      final response = await http.get(Uri.parse(endpoint));
      if (response.statusCode == 200) {
      final Map<String, dynamic> body = jsonDecode(response.body);
      final List<dynamic> forecastDays = body['forecast']['forecastday'];

      
      final List<HourlyWeather> hourlyWeatherList = forecastDays
          .expand((day) => (day['hour'] as List)
              .map((hourData) => HourlyWeather.fromJson(hourData)))
          .toList();

              Logger().e(hourlyWeatherList.length);
              return hourlyWeatherList;
      
      }
      else{
        Logger().e(response.statusCode);
        return [];
        
      }
      }
      catch (e) {
        Logger().e(e);
        return [];
      }

}

Future<Astromodel?>getAstronomyData(String query)async{
  final endpoint = "http://api.weatherapi.com/v1/astronomy.json?$apiKey&q=$query";

  final response = await http.get(Uri.parse(endpoint));
  if(response.statusCode == 200){
    
    Map<String,dynamic>body = jsonDecode(response.body);
    final astroModel = Astromodel.fromJson(body['astronomy']['astro']);
    return astroModel;

  } else {
    Logger().e( response.statusCode);
    return null;
  }

}

}