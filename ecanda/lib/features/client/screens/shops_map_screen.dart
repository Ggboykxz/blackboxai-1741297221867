import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../products/models/shop_model.dart';

class ShopsMapScreen extends StatefulWidget {
  const ShopsMapScreen({super.key});

  @override
  State<ShopsMapScreen> createState() => _ShopsMapScreenState();
}

class _ShopsMapScreenState extends State<ShopsMapScreen> {
  GoogleMapController? _mapController;
  final Set<Marker> _markers = {};
  
  // Libreville coordinates
  static const LatLng _center = LatLng(0.4162, 9.4673);

  @override
  void initState() {
    super.initState();
    _loadShops();
  }

  Future<void> _loadShops() async {
    final shopsSnapshot = await FirebaseFirestore.instance
        .collection(AppConstants.shopsCollection)
        .get();

    final markers = shopsSnapshot.docs.map((doc) {
      final shop = Shop.fromFirestore(doc);
      return Marker(
        markerId: MarkerId(shop.id),
        position: LatLng(
          shop.location.latitude,
          shop.location.longitude,
        ),
        infoWindow: InfoWindow(
          title: shop.name,
          snippet: shop.description,
        ),
        icon: BitmapDescriptor.defaultMarkerWithHue(
          BitmapDescriptor.hueGreen,
        ),
      );
    }).toSet();

    setState(() {
      _markers.addAll(markers);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Boutiques à proximité'),
      ),
      body: GoogleMap(
        onMapCreated: (controller) {
          _mapController = controller;
        },
        initialCameraPosition: const CameraPosition(
          target: _center,
          zoom: 12.0,
        ),
        markers: _markers,
        myLocationEnabled: true,
        myLocationButtonEnabled: true,
        mapType: MapType.normal,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          _showShopsList();
        },
        backgroundColor: AppTheme.primaryGreen,
        icon: const Icon(Icons.list),
        label: const Text('Liste des boutiques'),
      ),
    );
  }

  void _showShopsList() {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection(AppConstants.shopsCollection)
              .snapshots(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            final shops = snapshot.data!.docs
                .map((doc) => Shop.fromFirestore(doc))
                .toList();

            return ListView.builder(
              itemCount: shops.length,
              itemBuilder: (context, index) {
                final shop = shops[index];
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppTheme.primaryGreen,
                    child: const Icon(Icons.store, color: Colors.white),
                  ),
                  title: Text(shop.name),
                  subtitle: Text(shop.location.address),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.pop(context);
                    _mapController?.animateCamera(
                      CameraUpdate.newLatLngZoom(
                        LatLng(
                          shop.location.latitude,
                          shop.location.longitude,
                        ),
                        15.0,
                      ),
                    );
                  },
                );
              },
            );
          },
        );
      },
    );
  }
}
