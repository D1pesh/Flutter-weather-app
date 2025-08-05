import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/weather_provider.dart';
import '../widgets/weather_card.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Favorites'),
        centerTitle: true,
      ),
      body: Consumer<WeatherProvider>(
        builder: (context, weatherProvider, child) {
          if (weatherProvider.favoriteWeathers.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.favorite_border,
                    size: 80,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No favorite cities yet',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Add cities to your favorites to see them here',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.grey[500],
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              // Refresh favorite weathers
              // This would typically reload the favorite weathers
            },
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: weatherProvider.favoriteWeathers.length,
              itemBuilder: (context, index) {
                final weather = weatherProvider.favoriteWeathers[index];
                return WeatherCard(
                  weather: weather,
                  showFavoriteButton: true,
                  isFavorite: true,
                  onFavoriteToggle: () {
                    weatherProvider.removeFromFavorites(weather.cityName);
                  },
                  onTap: () {
                    // Navigate to detailed weather view or update current weather
                    weatherProvider.getWeatherByCity(weather.cityName);
                    Navigator.pop(context); // Go back to home screen
                  },
                );
              },
            ),
          );
        },
      ),
    );
  }
} 