import 'package:flutter/material.dart';
import '../models/weather_model.dart';
import '../services/weather_service.dart';
import '../services/location_service.dart';
import '../providers/auth_provider.dart';

class WeatherProvider extends ChangeNotifier {
  final WeatherService _weatherService = WeatherService();
  final LocationService _locationService = LocationService();
  final AuthProvider _authProvider;

  WeatherModel? _currentWeather;
  List<WeatherModel> _favoriteWeathers = [];
  List<String> _recentSearches = [];
  bool _isLoading = false;
  String? _error;

  WeatherModel? get currentWeather => _currentWeather;
  List<WeatherModel> get favoriteWeathers => _favoriteWeathers;
  List<String> get recentSearches => _recentSearches;
  bool get isLoading => _isLoading;
  String? get error => _error;

  WeatherProvider(this._authProvider) {
    _loadUserData();
  }

  void _loadUserData() {
    if (_authProvider.userData != null) {
      _recentSearches = _authProvider.userData!.recentSearches;
      _loadFavoriteWeathers();
    }
  }

  Future<void> _loadFavoriteWeathers() async {
    if (_authProvider.userData != null) {
      _favoriteWeathers.clear();
      for (String city in _authProvider.userData!.favoriteCities) {
        try {
          final weather = await _weatherService.getWeatherByCity(city);
          _favoriteWeathers.add(weather);
        } catch (e) {
          print('Error loading weather for $city: $e');
        }
      }
      notifyListeners();
    }
  }

  Future<void> getWeatherByCity(String cityName) async {
    _setLoading(true);
    _clearError();
    
    try {
      final weather = await _weatherService.getWeatherByCity(cityName);
      _currentWeather = weather;
      _addToRecentSearches(cityName);
      _updateUserData();
    } catch (e) {
      print('Weather provider city error: $e');
      if (e.toString().contains('API key not configured')) {
        _setError('Weather API not configured. Please check your OpenWeatherMap API key.');
      } else if (e.toString().contains('City not found')) {
        _setError('City not found: $cityName');
      } else if (e.toString().contains('TimeoutException')) {
        _setError('Request timed out. Please check your internet connection.');
      } else {
        _setError('Failed to load weather for $cityName');
      }
    } finally {
      _setLoading(false);
    }
  }

  Future<void> getWeatherByLocation() async {
    _setLoading(true);
    _clearError();
    
    try {
      final position = await _locationService.getCurrentPosition();
      if (position != null) {
        try {
          final weather = await _weatherService.getWeatherByLocation(
            position.latitude,
            position.longitude,
          );
          _currentWeather = weather;
          _addToRecentSearches(weather.cityName);
          _updateUserData();
        } catch (weatherError) {
          print('Weather API error: $weatherError');
          _setError('Failed to load weather data. Please try again.');
        }
      } else {
        _setError('Location access required. Please enable location permissions in settings.');
      }
    } catch (e) {
      print('Weather provider location error: $e');
      if (e.toString().contains('TimeoutException')) {
        _setError('Location request timed out. Please try again or search for a city.');
      } else {
        _setError('Failed to get location. Please try searching for a city instead.');
      }
    } finally {
      _setLoading(false);
    }
  }

  Future<void> addToFavorites(String cityName) async {
    if (_authProvider.userData != null) {
      final updatedUser = _authProvider.userData!.copyWith(
        favoriteCities: [..._authProvider.userData!.favoriteCities, cityName],
      );
      await _authProvider.updateUserData(updatedUser);
      await _loadFavoriteWeathers();
    }
  }

  Future<void> removeFromFavorites(String cityName) async {
    if (_authProvider.userData != null) {
      final updatedUser = _authProvider.userData!.copyWith(
        favoriteCities: _authProvider.userData!.favoriteCities
            .where((city) => city != cityName)
            .toList(),
      );
      await _authProvider.updateUserData(updatedUser);
      await _loadFavoriteWeathers();
    }
  }

  bool isFavorite(String cityName) {
    return _authProvider.userData?.favoriteCities.contains(cityName) ?? false;
  }

  void _addToRecentSearches(String cityName) {
    if (_authProvider.userData != null) {
      final searches = List<String>.from(_recentSearches);
      searches.remove(cityName);
      searches.insert(0, cityName);
      if (searches.length > 10) {
        searches.removeLast();
      }
      _recentSearches = searches;
      _updateUserData();
    }
  }

  Future<void> _updateUserData() async {
    if (_authProvider.userData != null) {
      final updatedUser = _authProvider.userData!.copyWith(
        recentSearches: _recentSearches,
      );
      await _authProvider.updateUserData(updatedUser);
    }
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String error) {
    _error = error;
    notifyListeners();
  }

  void _clearError() {
    _error = null;
    notifyListeners();
  }

  void clearError() {
    _clearError();
  }
} 