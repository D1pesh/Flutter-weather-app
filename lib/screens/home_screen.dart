import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/weather_provider.dart';
import '../widgets/weather_background.dart';
import '../widgets/weather_card.dart';
import '../widgets/city_search_bar.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // Load weather for current location on app start
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<WeatherProvider>().getWeatherByLocation();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<WeatherProvider, AuthProvider>(
      builder: (context, weatherProvider, authProvider, child) {
        return WeatherBackground(
          weather: weatherProvider.currentWeather,
          child: Scaffold(
            backgroundColor: Colors.transparent,
            body: SafeArea(
              child: Column(
                children: [
                  // App Bar with User Info
                  _buildAppBar(context, authProvider),
                  
                  // Search Bar
                  CitySearchBar(
                    onSearch: (city) => weatherProvider.getWeatherByCity(city),
                    recentSearches: weatherProvider.recentSearches,
                    onLocationTap: () => weatherProvider.getWeatherByLocation(),
                  ),
                  
                  // Error Message
                  if (weatherProvider.error != null)
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 16),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.red.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.red.withOpacity(0.3)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.error, color: Colors.red),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              weatherProvider.error!,
                              style: const TextStyle(color: Colors.red),
                            ),
                          ),
                          IconButton(
                            onPressed: weatherProvider.clearError,
                            icon: const Icon(Icons.close, color: Colors.red),
                          ),
                        ],
                      ),
                    ),
                  
                  // Weather Content
                  Expanded(
                    child: weatherProvider.isLoading
                        ? const Center(
                            child: CircularProgressIndicator(),
                          )
                        : weatherProvider.currentWeather != null
                            ? _buildWeatherContent(context, weatherProvider)
                            : _buildEmptyState(context),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildAppBar(BuildContext context, AuthProvider authProvider) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          // User Avatar
          if (authProvider.userData?.photoURL != null)
            CircleAvatar(
              backgroundImage: NetworkImage(authProvider.userData!.photoURL!),
              radius: 20,
            )
          else
            CircleAvatar(
              backgroundColor: Theme.of(context).colorScheme.primary,
              child: Text(
                authProvider.userData?.displayName.substring(0, 1).toUpperCase() ?? 'U',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
          
          const SizedBox(width: 12),
          
          // Welcome Text
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Welcome back,',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.white.withOpacity(0.8),
                  ),
                ),
                Text(
                  authProvider.userData?.displayName ?? 'User',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          
          // Settings Button
          IconButton(
            onPressed: () {
              // Navigate to settings
              Navigator.pushNamed(context, '/settings');
            },
            icon: const Icon(Icons.settings, color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _buildWeatherContent(BuildContext context, WeatherProvider weatherProvider) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Main Weather Card
          WeatherCard(
            weather: weatherProvider.currentWeather!,
            showFavoriteButton: true,
            isFavorite: weatherProvider.isFavorite(weatherProvider.currentWeather!.cityName),
            onFavoriteToggle: () {
              final cityName = weatherProvider.currentWeather!.cityName;
              if (weatherProvider.isFavorite(cityName)) {
                weatherProvider.removeFromFavorites(cityName);
              } else {
                weatherProvider.addToFavorites(cityName);
              }
            },
          ),
          
          const SizedBox(height: 24),
          
          // Additional Weather Info
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Additional Information',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildInfoItem(
                        context,
                        Icons.compress,
                        'Pressure',
                        '${weatherProvider.currentWeather!.pressure} hPa',
                      ),
                      _buildInfoItem(
                        context,
                        Icons.visibility,
                        'Visibility',
                        '${(weatherProvider.currentWeather!.visibility / 1000).round()} km',
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem(
    BuildContext context,
    IconData icon,
    String label,
    String value,
  ) {
    return Column(
      children: [
        Icon(icon, size: 24, color: Theme.of(context).colorScheme.primary),
        const SizedBox(height: 8),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Colors.grey[600],
          ),
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.cloud,
            size: 80,
            color: Colors.white.withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          Text(
            'Search for a city to get weather information',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Colors.white.withOpacity(0.8),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
} 