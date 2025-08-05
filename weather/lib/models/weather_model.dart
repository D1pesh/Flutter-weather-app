class WeatherModel {
  final double temperature;
  final String description;
  final String icon;
  final int humidity;
  final double windSpeed;
  final String cityName;
  final String country;
  final DateTime timestamp;
  final double feelsLike;
  final int pressure;
  final double visibility;

  WeatherModel({
    required this.temperature,
    required this.description,
    required this.icon,
    required this.humidity,
    required this.windSpeed,
    required this.cityName,
    required this.country,
    required this.timestamp,
    required this.feelsLike,
    required this.pressure,
    required this.visibility,
  });

  factory WeatherModel.fromJson(Map<String, dynamic> json) {
    try {
      return WeatherModel(
        temperature: (json['main']?['temp'] as num?)?.toDouble() ?? 0.0,
        description: json['weather']?[0]?['description'] as String? ?? 'Unknown',
        icon: json['weather']?[0]?['icon'] as String? ?? '01d',
        humidity: json['main']?['humidity'] as int? ?? 0,
        windSpeed: (json['wind']?['speed'] as num?)?.toDouble() ?? 0.0,
        cityName: json['name'] as String? ?? 'Unknown City',
        country: json['sys']?['country'] as String? ?? 'Unknown',
        timestamp: DateTime.fromMillisecondsSinceEpoch((json['dt'] as int?) ?? DateTime.now().millisecondsSinceEpoch),
        feelsLike: (json['main']?['feels_like'] as num?)?.toDouble() ?? 0.0,
        pressure: json['main']?['pressure'] as int? ?? 0,
        visibility: (json['visibility'] as num?)?.toDouble() ?? 10000.0,
      );
    } catch (e) {
      throw Exception('Invalid weather data format: $e');
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'temperature': temperature,
      'description': description,
      'icon': icon,
      'humidity': humidity,
      'windSpeed': windSpeed,
      'cityName': cityName,
      'country': country,
      'timestamp': timestamp.millisecondsSinceEpoch,
      'feelsLike': feelsLike,
      'pressure': pressure,
      'visibility': visibility,
    };
  }

  WeatherCondition get condition {
    final desc = description.toLowerCase();
    if (desc.contains('rain') || desc.contains('drizzle')) {
      return WeatherCondition.rainy;
    } else if (desc.contains('cloud')) {
      return WeatherCondition.cloudy;
    } else if (desc.contains('snow')) {
      return WeatherCondition.snowy;
    } else if (desc.contains('thunder')) {
      return WeatherCondition.stormy;
    } else if (desc.contains('fog') || desc.contains('mist')) {
      return WeatherCondition.foggy;
    } else {
      return WeatherCondition.sunny;
    }
  }
}

enum WeatherCondition {
  sunny,
  cloudy,
  rainy,
  snowy,
  stormy,
  foggy,
} 