/// Model representing a scanned business card
class BusinessCard {
  final String id;
  final String name;
  final String? company;
  final String? email;
  final String? phone;
  final String? address;
  final String? rawText;
  final String? imagePath;

  BusinessCard({
    required this.id,
    required this.name,
    this.company,
    this.email,
    this.phone,
    this.address,
    this.rawText,
    this.imagePath,
  });

  /// Convert object to JSON for local storage
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'company': company,
    'email': email,
    'phone': phone,
    'address': address,
    'rawText': rawText,
    'imagePath': imagePath,
  };

  /// Deserialize JSON to object
  factory BusinessCard.fromJson(Map<String, dynamic> json) => BusinessCard(
    id: json['id'] as String,
    name: json['name'] as String,
    company: json['company'] as String?,
    email: json['email'] as String?,
    phone: json['phone'] as String?,
    address: json['address'] as String?,
    rawText: json['rawText'] as String?,
    imagePath: json['imagePath'] as String?,
  );
}
