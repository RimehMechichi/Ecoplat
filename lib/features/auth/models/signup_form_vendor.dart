

class SignupVendorForm {
  String username;
  String email;
  String password;
  String storeName;
  String firstName;
  String lastName;
  String phone;
  String address;
  double latitude;
  double longitude;

  SignupVendorForm({
    required this.username,
    required this.email,
    required this.password,
    required this.storeName,
    required this.firstName,
    required this.lastName,
    required this.phone,
    required this.address,
    required this.latitude,
    required this.longitude,
  });


  SignupVendorForm copyWith({
    String? username,
    String? email,
    String? password,
    String? storeName,
    String? firstName,
    String? lastName,
    String? phone,
    String? address,
    double? latitude,
    double? longitude,
  }) {
    return SignupVendorForm(
      username: username ?? this.username,
      email: email ?? this.email,
      password: password ?? this.password,
      storeName: storeName ?? this.storeName,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
    );
  }

  // To JSON method
  Map<String, dynamic> toJson() {
    return {
      'username': username,
      'email': email,
      'password': password,
      'store_name': storeName,
      'first_name': firstName,
      'last_name': lastName,
      'phone': phone,
      'address': address,

    };
  }


  // Optional: Helper method to get an empty form for initialization
  static SignupVendorForm empty() {
    return SignupVendorForm(
      username: '',
      email: '',
      password: '',
      storeName: '',
      firstName: '',
      lastName: '',
      phone: '',
      address: '',
      latitude: 0.0,
      longitude: 0.0,
    );
  }

  // Optional: Helper method to check if form is valid
  bool isValid() {
    return username.isNotEmpty &&
        email.isNotEmpty &&
        password.isNotEmpty &&
        storeName.isNotEmpty &&
        firstName.isNotEmpty &&
        lastName.isNotEmpty &&
        phone.isNotEmpty &&
        address.isNotEmpty;
  }


}