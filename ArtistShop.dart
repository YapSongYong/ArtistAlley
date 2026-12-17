import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'Catalogue.dart';
import '/../colorcodes.dart'; // Adjust path if needed
import '/../common_widgets.dart'; // Import containing CustomTopBar & CustomBottomNavBar

class ArtistShop extends StatefulWidget {
  final String conventionId;
  final String conventionName;

  const ArtistShop({
    super.key,
    required this.conventionId,
    required this.conventionName,
  });

  @override
  State<ArtistShop> createState() => _ArtistShopState();
}

class _ArtistShopState extends State<ArtistShop> {
  /// Takes WHATEVER string Firestore gives us ("kuu.png", "img/kuu.png", or "assets/img/kuu.png")
  /// and guarantees a valid Flutter asset path: "assets/img/kuu.png"
  static String _formatImagePath(String rawPath) {
    final trimmed = rawPath.trim();
    if (trimmed.isEmpty) return 'assets/img/placeholder.png';

    // 1. Return network URLs as-is
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }

    // 2. If it already has the full asset path, return it
    if (trimmed.startsWith('assets/img/')) {
      return trimmed;
    }

    // 3. Strip redundant prefix clutter if present (e.g. "assets/kuu.png" or "img/kuu.png")
    String cleanName = trimmed;
    if (cleanName.startsWith('assets/')) {
      cleanName = cleanName.substring(7);
    }
    if (cleanName.startsWith('img/')) {
      cleanName = cleanName.substring(4);
    }

    // 4. Output standard path: assets/img/kuu.png
    return 'assets/img/$cleanName';
  }

  late final Stream<QuerySnapshot<Map<String, dynamic>>> _vendorsStream;

  @override
  void initState() {
    super.initState();

    // Stream vendors subcollection for this convention
    _vendorsStream = FirebaseFirestore.instance
        .collection('Conventions')
        .doc(widget.conventionId)
        .collection('vendors')
        .orderBy('vendorName')
        .snapshots();
  }

  void _onVendorTapped(String vendorDocId, Map<String, dynamic> vendorData) {
    final vendorName = vendorData['vendorName'] as String? ?? 'Unknown';
    final vendorId = vendorData['vendorID'] as String? ?? '';
    final rawImg = vendorData['vendorImg'] as String? ?? '';

    // Safely format path before opening catalogue
    final bannerImage = _formatImagePath(rawImg);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Catalogue(
          conventionId: widget.conventionId,
          vendorDocId: vendorDocId,
          vendorName: vendorName,
          vendorHandle: '$vendorName Booth: $vendorId',
          bannerImage: bannerImage,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: customGold[200] ?? const Color(0xFFFDF3DD),
      body: SafeArea(
        child: Column(
          children: [
            // Top Header Row with explicit Back Arrow and CustomTopBar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.black, size: 28),
                    onPressed: () => Navigator.pop(context),
                    tooltip: 'Back',
                  ),
                  Expanded(
                    child: CustomTopBar(
                      title: widget.conventionName.isNotEmpty
                          ? widget.conventionName
                          : 'Shop',
                      isHomePage: false,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  stream: _vendorsStream,
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return Center(
                        child: Text('Something went wrong: ${snapshot.error}'),
                      );
                    }

                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(
                        child: CircularProgressIndicator(color: Colors.black),
                      );
                    }

                    final docs = snapshot.data?.docs ?? [];

                    if (docs.isEmpty) {
                      return const Center(
                        child: Text(
                          'No vendors found for this convention yet.',
                          textAlign: TextAlign.center,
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
                        childAspectRatio: 0.85,
                      ),
                      itemBuilder: (context, index) {
                        final doc = docs[index];
                        final data = doc.data();
                        final rawImg = data['vendorImg'] as String? ?? '';

                        final formattedImagePath = _formatImagePath(rawImg);

                        return _VendorTile(
                          name: data['vendorName'] as String? ?? 'Unknown',
                          boothCode: data['vendorID'] as String? ?? '',
                          imageSource: formattedImagePath,
                          onTap: () => _onVendorTapped(doc.id, data),
                        );
                      },
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
      // Shared Custom Navigation Bar (Shop tab selected: index 2)
      bottomNavigationBar: const CustomBottomNavBar(selectedIndex: 2),
    );
  }
}

class _VendorTile extends StatelessWidget {
  final String name;
  final String boothCode;
  final String imageSource;
  final VoidCallback onTap;

  const _VendorTile({
    required this.name,
    required this.boothCode,
    required this.imageSource,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bool isNetworkImage =
        imageSource.startsWith('http://') || imageSource.startsWith('https://');

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: Colors.black, width: 1.5),
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            Expanded(
              child: isNetworkImage
                  ? Image.network(
                      imageSource,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => _buildFallback(),
                    )
                  : Image.asset(
                      imageSource,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => _buildFallback(),
                    ),
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: customGold[500],
                border: const Border(top: BorderSide(color: Colors.black, width: 1.5)),
              ),
              child: Text(
                '$name ($boothCode)',
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                  color: Colors.black,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFallback() {
    return Container(
      color: Colors.grey[200],
      alignment: Alignment.center,
      child: Text(
        name,
        textAlign: TextAlign.center,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
    );
  }
}