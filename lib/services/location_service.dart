import 'dart:convert';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:todo_app/utils/constants.dart';

class Weather {
  final double temperature;
  final String condition;
  final String cityName;

  Weather({
    required this.temperature,
    required this.condition,
    required this.cityName,
  });

  factory Weather.fromJson(Map<String, dynamic> json) {
    final weatherList = json['weather'] as List<dynamic>? ?? [];
    final condition = weatherList.isNotEmpty ? weatherList[0]['main'] as String : 'Unknown';
    final temp = (json['main']?['temp'] as num?)?.toDouble() ?? 0.0;
    final city = json['name'] as String? ?? 'Unknown';

    return Weather(
      temperature: temp,
      condition: condition,
      cityName: city,
    );
  }
}

class LocationService {
  LocationService._();
  static final LocationService instance = LocationService._();

  Future<Position> getCurrentLocation() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw Exception('Location services are disabled.');
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.deniedForever) {
      throw Exception('Location permissions are permanently denied.');
    }

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission != LocationPermission.always &&
          permission != LocationPermission.whileInUse) {
        throw Exception('Location permissions are denied.');
      }
    }

    return await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
  }

  Future<Weather> fetchWeather(double latitude, double longitude) async {
    final url = Uri.parse(
      '${Constants.openWeatherApiEndpoint}?lat=$latitude&lon=$longitude&units=metric&appid=${Constants.openWeatherApiKey}',
    );

    final response = await http.get(url);

    if (response.statusCode != 200) {
      throw Exception('Failed to fetch weather data');
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    return Weather.fromJson(json);
  }
}
