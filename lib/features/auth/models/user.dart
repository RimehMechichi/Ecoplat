class User {
  final int id;
  final String username;
  final String email;
  final String firstName;
  final String lastName;
  final String displayName;
  final double? latitude;   
  final double? longitude;  
  final String? phone; 

  User({
    required this.id,
    required this.username,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.displayName,
    this.latitude,          
    this.longitude,         
    this.phone,             
  });

  factory User.fromJson(Map<String, dynamic> json) {
    String firstName = json['first_name'] ?? '';
    String lastName = json['last_name'] ?? '';
    String displayName = json['name'] ?? json['display_name'] ?? '';
    
    if (firstName.isEmpty && lastName.isEmpty && displayName.isNotEmpty) {
      final nameParts = displayName.split(' ');
      firstName = nameParts.isNotEmpty ? nameParts.first : '';
      lastName = nameParts.length > 1 ? nameParts.sublist(1).join(' ') : '';
    }
    
    if (firstName.isEmpty && lastName.isEmpty && json['name'] != null) {
      final nameParts = json['name'].split(' ');
      firstName = nameParts.isNotEmpty ? nameParts.first : '';
      lastName = nameParts.length > 1 ? nameParts.sublist(1).join(' ') : '';
    }

    return User(
      id: json['id'] ?? 0,
      username: json['username'] ?? json['slug'] ?? '',
      email: json['email'] ?? '',
      firstName: firstName,
      lastName: lastName,
      displayName: displayName.isNotEmpty ? displayName : '$firstName $lastName'.trim(),
      latitude: _parseDouble(json['lat'] ?? json['latitude']),    
      longitude: _parseDouble(json['lng'] ?? json['longitude']),  
      phone: json['phone'] ?? json['billing']?['phone'] ?? '',
    );
  }

  static double? _parseDouble(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }

  bool get hasLocation => latitude != null && longitude != null; 
  
  String get fullName => '$firstName $lastName'.trim().isNotEmpty 
      ? '$firstName $lastName'.trim() 
      : displayName;

  User copyWith({
    int? id,
    String? username,
    String? email,
    String? firstName,
    String? lastName,
    String? displayName,
    double? latitude,     
    double? longitude,    
    String? phone,
  }) {
    return User(
      id: id ?? this.id,
      username: username ?? this.username,
      email: email ?? this.email,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      displayName: displayName ?? this.displayName,
      latitude: latitude ?? this.latitude,    
      longitude: longitude ?? this.longitude, 
      phone: phone ?? this.phone,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'first_name': firstName,
      'last_name': lastName,
      'name': displayName,
      if (latitude != null) 'lat': latitude,    
      if (longitude != null) 'lng': longitude, 
      if (phone != null) 'phone': phone,
    };
  }
}