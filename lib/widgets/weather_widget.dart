import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../utils/constants.dart';

class WeatherWidget extends StatefulWidget {
  const WeatherWidget({super.key});

  @override
  State<WeatherWidget> createState() => _WeatherWidgetState();
}

class _WeatherWidgetState extends State<WeatherWidget> {
  bool _isLoading = true;
  String? _error;
  double? _temperature;
  String? _description;
  String? _iconUrl;

  @override
  void initState() {
    super.initState();
    _fetchWeather();
  }

  Future<void> _fetchWeather() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final url = Uri.parse(
          '${Constants.openWeatherApiEndpoint}?q=${Constants.defaultCity}&appid=${Constants.openWeatherApiKey}&units=metric&lang=fr');
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final main = data['main'] as Map<String, dynamic>;
        final weather = (data['weather'] as List).first as Map<String, dynamic>;
        setState(() {
          _temperature = (main['temp'] as num).toDouble();
          _description = weather['description'] as String;
          final iconCode = weather['icon'] as String;
          _iconUrl = 'https://openweathermap.org/img/wn/$iconCode@2x.png';
          _isLoading = false;
        });
      } else {
        setState(() {
          _error = 'Erreur serveur météo';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Erreur de récupération météo';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: const [
              CircularProgressIndicator(),
              SizedBox(width: 16),
              Text('Chargement de la météo...'),
            ],
          ),
        ),
      );
    }
    if (_error != null) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            _error!,
            style: const TextStyle(color: Colors.redAccent),
          ),
        ),
      );
    }
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            if (_iconUrl != null)
              Image.network(
                _iconUrl!,
                width: 64,
                height: 64,
                fit: BoxFit.cover,
              ),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${_temperature?.toStringAsFixed(1)} °C',
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                if (_description != null)
                  Text(
                    _description!.replaceFirst(_description![0], _description![0].toUpperCase()),
                    style: const TextStyle(fontSize: 16),
                  ),
                Text(
                  Constants.defaultCity,
                  style: const TextStyle(fontSize: 14, color: Colors.grey),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
