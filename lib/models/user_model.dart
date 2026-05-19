class UserModel {
  final String id;
  String fullName;
  String email;
  String phoneNumber;
  String address;
  String cardNumber;
  String cardHolderName;
  String cardExpiry;
  DateTime? createdAt;

  UserModel({
    required this.id,
    required this.fullName,
    required this.email,
    this.phoneNumber = '',
    this.address = '',
    this.cardNumber = '',
    this.cardHolderName = '',
    this.cardExpiry = '',
    this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'uid': id,
      'name': fullName,
      'email': email,
      'phoneNumber': phoneNumber,
      'address': address,
      'cardNumber': cardNumber,
      'cardHolderName': cardHolderName,
      'cardExpiry': cardExpiry,
      'createdAt': createdAt?.toIso8601String(),
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['uid'] ?? '',
      fullName: map['name'] ?? '',
      email: map['email'] ?? '',
      phoneNumber: map['phoneNumber'] ?? '',
      address: map['address'] ?? '',
      cardNumber: map['cardNumber'] ?? '',
      cardHolderName: map['cardHolderName'] ?? '',
      cardExpiry: map['cardExpiry'] ?? '',
      createdAt: map['createdAt'] != null ? DateTime.parse(map['createdAt']) : null,
    );
  }
}
