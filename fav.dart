import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../colorcodes.dart';
import '../common_widgets.dart';
import '../testuser.dart';

class FavouritesPage extends StatelessWidget {
  const FavouritesPage({super.key});

  /// Helper to safely format asset paths matching the Catalogue page logic
  static String formatAssetPath(String rawPath) {
    final trimmed = rawPath.trim();
    if (trimmed.isEmpty) return 'assets/img/Kuu_Dia.png';
    if (trimmed.startsWith('assets/')) return trimmed;
    if (trimmed.startsWith('img/')) return 'assets/$trimmed';
    return 'assets/img/$trimmed';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: customGold[200],
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar Row with Back Navigation
            Padding(
              padding: const EdgeInsets.only(left: 8.0, right: 16.0, top: 4.0),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new,
                        color: Colors.black),
                    onPressed: () {
                      if (Navigator.canPop(context)) {
                        Navigator.pop(context);
                      } else {
                        Navigator.pushReplacementNamed(context, '/home');
                      }
                    },
                  ),
                  const Expanded(
                    child: CustomTopBar(
                      title: 'F a v o u r i t e s',
                      isProfilePage: true,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Firestore Data Stream
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('Users')
                    .doc(testUserId)
                    .collection('favourites')
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(color: Colors.black),
                    );
                  }

                  if (snapshot.hasError) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Text(
                          'Error loading favourites: ${snapshot.error}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.red,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    );
                  }

                  final docs = snapshot.data?.docs ?? [];

                  if (docs.isEmpty) {
                    return Center(
                      child: Container(
                        padding: const EdgeInsets.all(24),
                        margin: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: customGold[300],
                          border: Border.all(color: Colors.black, width: 1.5),
                          borderRadius: BorderRadius.circular(25),
                        ),
                        child: const Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.favorite_border,
                                size: 48, color: Colors.black54),
                            SizedBox(height: 12),
                            Text(
                              'No Favourites Saved',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  return ListView.builder(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16.0, vertical: 8.0),
                    itemCount: docs.length,
                    itemBuilder: (context, index) {
                      final doc = docs[index];
                      final item = doc.data() as Map<String, dynamic>? ?? {};
                      final name = item['name'] ?? 'Favourite Item';
                      final description = item['description'] ?? '';
                      final rawImage = (item['image'] ?? '').toString();
                      final assetPath = formatAssetPath(rawImage);

                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: customGold[300],
                          border: Border.all(color: Colors.black, width: 1.5),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 8),
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              width: 50,
                              height: 50,
                              decoration: BoxDecoration(
                                color: customGold[500],
                                border:
                                    Border.all(color: Colors.black, width: 1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Image.asset(
                                assetPath,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return const Icon(
                                    Icons.image_not_supported_outlined,
                                    size: 24,
                                    color: Colors.black54,
                                  );
                                },
                              ),
                            ),
                          ),
                          title: Text(
                            name,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Colors.black,
                            ),
                          ),
                          subtitle: description.toString().isNotEmpty
                              ? Text(
                                  description,
                                  style:
                                      const TextStyle(color: Colors.black87),
                                )
                              : null,
                          trailing: IconButton(
                            icon: const Icon(Icons.favorite, color: Colors.red),
                            tooltip: 'Remove from favourites',
                            onPressed: () async {
                              await doc.reference.delete();
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content:
                                        Text('$name removed from favourites'),
                                    duration: const Duration(seconds: 2),
                                    backgroundColor: Colors.black,
                                  ),
                                );
                              }
                            },
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}