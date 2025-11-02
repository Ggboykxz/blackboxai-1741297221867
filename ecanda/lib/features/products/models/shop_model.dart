import 'package:equatable/equatable.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ShopLocation extends Equatable {
  final double latitude;
  final double longitude;
  final String address;

  const ShopLocation({
    required this.latitude,
    required this.longitude,
    required this.address,
  });

  factory ShopLocation.fromMap(Map<String, dynamic> map) {
    return ShopLocation(
      latitude: (map['latitude'] ?? 0).toDouble(),
      longitude: (map['longitude'] ?? 0).toDouble(),
      address: map['address'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'latitude': latitude,
      'longitude': longitude,
      'address': address,
    };
  }

  @override
  List<Object?> get props => [latitude, longitude, address];
}

class Shop extends Equatable {
  final String id;
  final String name;
  final String description;
  final String vendeurId;
  final String vendeurName;
  final String phone;
  final String? email;
  final ShopLocation location;
  final String? logoUrl;
  final List<String> categories;
  final bool isOpen;
  final String? openingHours;
  final double? rating;
  final int? reviewCount;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Shop({
    required this.id,
    required this.name,
    required this.description,
    required this.vendeurId,
    required this.vendeurName,
    required this.phone,
    this.email,
    required this.location,
    this.logoUrl,
    required this.categories,
    required this.isOpen,
    this.openingHours,
    this.rating,
    this.reviewCount,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Shop.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Shop(
      id: doc.id,
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      vendeurId: data['vendeurId'] ?? '',
      vendeurName: data['vendeurName'] ?? '',
      phone: data['phone'] ?? '',
      email: data['email'],
      location: ShopLocation.fromMap(data['location'] ?? {}),
      logoUrl: data['logoUrl'],
      categories: List<String>.from(data['categories'] ?? []),
      isOpen: data['isOpen'] ?? true,
      openingHours: data['openingHours'],
      rating: data['rating']?.toDouble(),
      reviewCount: data['reviewCount'],
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'description': description,
      'vendeurId': vendeurId,
      'vendeurName': vendeurName,
      'phone': phone,
      'email': email,
      'location': location.toMap(),
      'logoUrl': logoUrl,
      'categories': categories,
      'isOpen': isOpen,
      'openingHours': openingHours,
      'rating': rating,
      'reviewCount': reviewCount,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  Shop copyWith({
    String? id,
    String? name,
    String? description,
    String? vendeurId,
    String? vendeurName,
    String? phone,
    String? email,
    ShopLocation? location,
    String? logoUrl,
    List<String>? categories,
    bool? isOpen,
    String? openingHours,
    double? rating,
    int? reviewCount,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Shop(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      vendeurId: vendeurId ?? this.vendeurId,
      vendeurName: vendeurName ?? this.vendeurName,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      location: location ?? this.location,
      logoUrl: logoUrl ?? this.logoUrl,
      categories: categories ?? this.categories,
      isOpen: isOpen ?? this.isOpen,
      openingHours: openingHours ?? this.openingHours,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        description,
        vendeurId,
        vendeurName,
        phone,
        email,
        location,
        logoUrl,
        categories,
        isOpen,
        openingHours,
        rating,
        reviewCount,
        createdAt,
        updatedAt,
      ];
}
