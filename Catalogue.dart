import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'dart:async';

import '/Shopping/cart_data.dart';
import '../colorcodes.dart';
import '../common_widgets.dart';
import '../testuser.dart';
import '/Shopping/cartpage.dart'; // Make sure to adjust the import path to your CartPage file if needed

class Catalogue extends StatefulWidget {
  final String conventionId;
  final String vendorDocId;
  final String vendorName;
  final String vendorHandle;
  final String bannerImage;

  const Catalogue({
    super.key,
    this.conventionId = 'Creators_Super_Fest',
    required this.vendorDocId,
    required this.vendorName,
    required this.vendorHandle,
    required this.bannerImage,
  });

  @override
  State<Catalogue> createState() => _CatalogueState();
}

class _CatalogueState extends State<Catalogue> {
  final Set<String> _favorited = {};
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>?
  _favoritesSubscription;

  @override
  void initState() {
    super.initState();
    _initFavoritesListener();
  }

  @override
  void dispose() {
    _favoritesSubscription?.cancel();
    super.dispose();
  }

  /// Listen to user's favorites in Firestore to keep UI synchronized in real-time
  void _initFavoritesListener() {
    _favoritesSubscription = FirebaseFirestore.instance
        .collection('Users')
        .doc(testUserId)
        .collection('favourites')
        .snapshots()
        .listen((snapshot) {
          if (mounted) {
            setState(() {
              _favorited.clear();
              for (var doc in snapshot.docs) {
                _favorited.add(doc.id);
              }
            });
          }
        });
  }

  /// Subcollection path:
  /// Conventions / Creators_Super_Fest / vendors / kuu_artist / Catalogue
  CollectionReference<Map<String, dynamic>> get _catalogueRef =>
      FirebaseFirestore.instance
          .collection('Conventions')
          .doc(widget.conventionId)
          .collection('vendors')
          .doc(widget.vendorDocId)
          .collection('Catalogue');

  /// Helper to safely convert any raw string into a valid local asset path
  static String formatAssetPath(String rawPath) {
    final trimmed = rawPath.trim();
    if (trimmed.isEmpty) return 'assets/img/Kuu_Dia.png';
    if (trimmed.startsWith('assets/')) return trimmed;
    if (trimmed.startsWith('img/')) return 'assets/$trimmed';
    return 'assets/img/$trimmed';
  }

  /// Toggle favourite status in Firestore under Users/{testUserId}/favourites
  Future<void> _toggleFavorite(
    String productId,
    Map<String, dynamic> data,
  ) async {
    final favRef = FirebaseFirestore.instance
        .collection('Users')
        .doc(testUserId)
        .collection('favourites')
        .doc(productId);

    if (_favorited.contains(productId)) {
      await favRef.delete();
    } else {
      final productName = data['productName'] ?? data['name'] ?? 'Item';
      final rawImage =
          (data['productImg'] ?? data['productImage'] ?? data['image'] ?? '')
              .toString();
      final price = data['productPrice'] ?? data['price'];

      await favRef.set({
        'name': productName,
        'description': price != null ? '\$$price' : '',
        'image': rawImage,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
  }

  /// Adds the product to the Firestore Cart using CartData helper
  Future<void> _onAddTapped(Map<String, dynamic> data) async {
    final productName = data['productName'] ?? data['name'] ?? 'Item';
    final rawImage =
        (data['productImg'] ??
                data['productImage'] ??
                data['image'] ??
                'assets/img/SuperFestSmall.png')
            .toString();
    final price =
        (data['productPrice'] ?? data['price'] as num?)?.toDouble() ?? 0.0;

    try {
      await CartData.addItem({
        'productName': productName,
        'productPrice': price,
        'productImg': rawImage,
        'vendorName': widget.vendorName,
        'vendorDocId': widget.vendorDocId,
        'conventionId': widget.conventionId,
        'category': 'Merchandise',
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Added "$productName" to Cart',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            backgroundColor: customGold[500] ?? const Color(0xFFF7C948),
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 2),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
              side: const BorderSide(color: Colors.black, width: 1.5),
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to add to cart: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: customGold[200] ?? const Color(0xFFFDF3DD),
      // Floating Action Button replaced with a Cart Navigation button
      floatingActionButton: FloatingActionButton(
        backgroundColor: customGold[500] ?? const Color(0xFFF7C948),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Colors.black, width: 1.5),
        ),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const CartPage()),
          );
        },
        child: const Icon(Icons.shopping_cart_outlined, color: Colors.black),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Top Header Row with explicit Back Arrow and CustomTopBar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(
                      Icons.arrow_back,
                      color: Colors.black,
                      size: 28,
                    ),
                    onPressed: () => Navigator.pop(context),
                    tooltip: 'Back',
                  ),
                  const Expanded(
                    child: CustomTopBar(title: 'Catalogue', isHomePage: false),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Column(
                  children: [
                    // Vendor Banner
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(color: Colors.black, width: 2),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        children: [
                          Container(
                            width: double.infinity,
                            height: 100,
                            color: customGold[500] ?? const Color(0xFFF7C948),
                            child: Image.asset(
                              formatAssetPath(widget.bannerImage),
                              fit: BoxFit.contain,
                              errorBuilder: (_, __, ___) => Center(
                                child: Text(
                                  widget.vendorName,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w900,
                                    fontSize: 32,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            decoration: const BoxDecoration(
                              border: Border(
                                top: BorderSide(color: Colors.black, width: 2),
                              ),
                            ),
                            child: Text(
                              widget.vendorHandle,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Dynamic Subcollection Stream
                    Expanded(
                      child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                        stream: _catalogueRef.snapshots(),
                        builder: (context, snapshot) {
                          if (snapshot.hasError) {
                            return Center(
                              child: Text('Error: ${snapshot.error}'),
                            );
                          }

                          if (snapshot.connectionState ==
                              ConnectionState.waiting) {
                            return const Center(
                              child: CircularProgressIndicator(
                                color: Colors.black,
                              ),
                            );
                          }

                          final docs = snapshot.data?.docs ?? [];

                          if (docs.isEmpty) {
                            return const Center(
                              child: Text(
                                'No catalogue items available.',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                            );
                          }

                          return GridView.builder(
                            itemCount: docs.length,
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  crossAxisSpacing: 12,
                                  mainAxisSpacing: 12,
                                  childAspectRatio: 1,
                                ),
                            itemBuilder: (context, index) {
                              final doc = docs[index];
                              final data = doc.data();
                              final productId = doc.id;

                              final String productName =
                                  data['productName'] ?? data['name'] ?? 'Item';
                              final String rawImage =
                                  (data['productImg'] ??
                                          data['productImage'] ??
                                          data['image'] ??
                                          '')
                                      .toString();
                              final dynamic price =
                                  data['productPrice'] ?? data['price'];

                              return _ProductTile(
                                name: productName,
                                imagePath: formatAssetPath(rawImage),
                                price: price,
                                isFavorited: _favorited.contains(productId),
                                onFavoriteToggle: () =>
                                    _toggleFavorite(productId, data),
                                onAdd: () => _onAddTapped(data),
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const CustomBottomNavBar(selectedIndex: 2),
    );
  }
}

class _ProductTile extends StatelessWidget {
  final String name;
  final String imagePath;
  final dynamic price;
  final bool isFavorited;
  final VoidCallback onFavoriteToggle;
  final VoidCallback onAdd;

  const _ProductTile({
    required this.name,
    required this.imagePath,
    required this.price,
    required this.isFavorited,
    required this.onFavoriteToggle,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    Widget buildPlaceholderTile() {
      return Container(
        color: Colors.grey[300],
        padding: const EdgeInsets.all(8),
        alignment: Alignment.center,
        child: Text(
          name,
          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
          textAlign: TextAlign.center,
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.black, width: 1.5),
        borderRadius: BorderRadius.circular(14),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              imagePath,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return buildPlaceholderTile();
              },
            ),
          ),
          if (price != null)
            Positioned(
              top: 6,
              left: 6,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: customGold[500] ?? const Color(0xFFF7C948),
                  border: Border.all(color: Colors.black, width: 1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '\$$price',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
              ),
            ),
          Positioned(
            left: 6,
            bottom: 6,
            child: GestureDetector(
              onTap: onFavoriteToggle,
              child: CircleAvatar(
                radius: 14,
                backgroundColor: customGold[500] ?? const Color(0xFFF7C948),
                child: Icon(
                  isFavorited ? Icons.favorite : Icons.favorite_border,
                  size: 16,
                  color: isFavorited ? Colors.red : Colors.black,
                ),
              ),
            ),
          ),
          Positioned(
            right: 6,
            bottom: 6,
            child: GestureDetector(
              onTap: onAdd,
              child: const CircleAvatar(
                radius: 14,
                backgroundColor: Color(0xFFF7C948),
                child: Icon(Icons.add, size: 16, color: Colors.black),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
