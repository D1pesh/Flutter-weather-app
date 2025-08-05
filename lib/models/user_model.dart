class UserModel {
  final String uid;
  final String displayName;
  final String email;
  final String? photoURL;
  final List<String> favoriteCities;
  final List<String> recentSearches;
  final bool isDarkMode;

  UserModel({
    required this.uid,
    required this.displayName,
    required this.email,
    this.photoURL,
    this.favoriteCities = const [],
    this.recentSearches = const [],
    this.isDarkMode = false,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      uid: json['uid'] as String,
      displayName: json['displayName'] as String,
      email: json['email'] as String,
      photoURL: json['photoURL'] as String?,
      favoriteCities: List<String>.from(json['favoriteCities'] ?? []),
      recentSearches: List<String>.from(json['recentSearches'] ?? []),
      isDarkMode: json['isDarkMode'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'displayName': displayName,
      'email': email,
      'photoURL': photoURL,
      'favoriteCities': favoriteCities,
      'recentSearches': recentSearches,
      'isDarkMode': isDarkMode,
    };
  }

  UserModel copyWith({
    String? uid,
    String? displayName,
    String? email,
    String? photoURL,
    List<String>? favoriteCities,
    List<String>? recentSearches,
    bool? isDarkMode,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      displayName: displayName ?? this.displayName,
      email: email ?? this.email,
      photoURL: photoURL ?? this.photoURL,
      favoriteCities: favoriteCities ?? this.favoriteCities,
      recentSearches: recentSearches ?? this.recentSearches,
      isDarkMode: isDarkMode ?? this.isDarkMode,
    );
  }
} 