import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'ArtistShop.dart';
import '/../common_widgets.dart';
import '/../colorcodes.dart';

class ShopConvention extends StatefulWidget {
  const ShopConvention({super.key});

  @override
  State<ShopConvention> createState() => _ShopConventionState();
}

class _ShopConventionState extends State<ShopConvention> {
  /// Safety helper: Ensures any local asset image path always starts with 'assets/img/'
  static String _formatImagePath(String rawPath) {
    if (rawPath.isEmpty) return '';
    if (rawPath.startsWith('http://') || rawPath.startsWith('https://')) {
      return rawPath;
    }
    if (rawPath.startsWith('assets/img/')) {
      return rawPath;
    }

    // Strip redundant leading prefixes if present
    final cleanName = rawPath
        .replaceFirst(RegExp(r'^assets/'), '')
        .replaceFirst(RegExp(r'^img/'), '');

    return 'assets/img/$cleanName';
  }

  // Fallback convention data with explicit 'assets/img/' path
  final List<Map<String, String>> _fallbackConventions = const [
    {
      'id': 'Creators_Super_Fest',
      'name': 'Creators Super Fest 2026',
      'image': 'assets/img/creators_super_fest.png',
    },
    {
      'id': 'afa_sg_26',
      'name': 'AFA SG 26',
      'image': 'assets/img/afa_sg.png',
    },
  ];

  @override
  void initState() {
    super.initState();
    // Safely seed Firestore only if documents are missing
    seedConventionsToFirebase();
  }

  /// Pushes missing fallback conventions to Firestore without overwriting existing data
  Future<void> seedConventionsToFirebase() async {
    final CollectionReference conventionsRef =
        FirebaseFirestore.instance.collection('Conventions');

    // Delete leftover test documents from previous runs
    final List<String> oldDocIdsToDelete = [
      'ksP3Mix22ig26JMaidGv',
      'Creatore_Super_Fest',
    ];

    for (String oldId in oldDocIdsToDelete) {
      final docRef = conventionsRef.doc(oldId);
      final docSnapshot = await docRef.get();
      if (docSnapshot.exists) {
        await docRef.delete();
      }
    }

    // Only write to Firestore if the document DOES NOT exist yet
    for (var convention in _fallbackConventions) {
      final docRef = conventionsRef.doc(convention['id']);
      final docSnapshot = await docRef.get();

      if (!docSnapshot.exists) {
        await docRef.set({
          'name': convention['name'],
          'image': _formatImagePath(convention['image'] ?? ''),
        });
      }
    }
  }

  void _onConventionTapped(String conventionId, String conventionName) {
    if (conventionId == 'afa_sg_26') {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const EventNotStartedScreen(),
        ),
      );
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ArtistShop(
            conventionId: conventionId,
            conventionName: conventionName,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: customGold[200] ?? const Color(0xFFFDF3DD),
      body: SafeArea(
        child: Column(
          children: [
            // Exact same layout structure and padding used in HomePage
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.0),
              child: CustomTopBar(
                title: 'S h o p',
                isHomePage: true, // Matches top bar alignment without back arrow offset
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('Conventions')
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(color: Colors.black),
                    );
                  }

                  final docs = snapshot.data?.docs ?? [];

                  final List<Map<String, String>> conventions = docs.isNotEmpty
                      ? docs.map((doc) {
                          final data = doc.data() as Map<String, dynamic>;
                          final String rawPath =
                              (data['image'] ?? data['img'] ?? '') as String;

                          return {
                            'id': doc.id,
                            'name': (data['name'] ?? '') as String,
                            'image': _formatImagePath(rawPath),
                          };
                        }).toList()
                      : _fallbackConventions.map((c) => {
                          'id': c['id']!,
                          'name': c['name']!,
                          'image': _formatImagePath(c['image']!),
                        }).toList();

                  return ListView.separated(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 0,
                    ),
                    itemCount: conventions.length + 1, // +1 for placeholder banner
                    separatorBuilder: (_, __) => const SizedBox(height: 16),
                    itemBuilder: (context, index) {
                      if (index == conventions.length) {
                        return const _PlaceholderBanner();
                      }
                      final convention = conventions[index];
                      return _ConventionBanner(
                        name: convention['name']!,
                        imagePath: convention['image']!,
                        onTap: () => _onConventionTapped(
                          convention['id']!,
                          convention['name']!,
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
      bottomNavigationBar: const CustomBottomNavBar(selectedIndex: 2),
    );
  }
}

class EventNotStartedScreen extends StatelessWidget {
  const EventNotStartedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: customGold[200] ?? const Color(0xFFFDF3DD),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back,
                        color: Colors.black, size: 28),
                    onPressed: () => Navigator.pop(context),
                    tooltip: 'Back',
                  ),
                  const Expanded(
                    child: CustomTopBar(
                      title: 'Notice',
                      isHomePage: false,
                    ),
                  ),
                ],
              ),
            ),
            const Expanded(
              child: Center(
                child: Padding(
                  padding: EdgeInsets.all(24.0),
                  child: Text(
                    'Event not started.\nPlease come back later!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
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

class _PlaceholderBanner extends StatelessWidget {
  const _PlaceholderBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 110,
      decoration: BoxDecoration(
        color: customGold[100] ?? const Color(0xFFF9E39E),
        border: Border.all(color: Colors.black, width: 1.5),
        borderRadius: BorderRadius.circular(16),
      ),
      alignment: Alignment.center,
      child: const Text(
        'More fun to be announced!',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 14,
          color: Colors.black54,
        ),
      ),
    );
  }
}

class _ConventionBanner extends StatelessWidget {
  final String name;
  final String imagePath;
  final VoidCallback onTap;

  const _ConventionBanner({
    super.key,
    required this.name,
    required this.imagePath,
    required this.onTap,
  });

  Widget _buildImage() {
    if (imagePath.startsWith('http://') || imagePath.startsWith('https://')) {
      return Image.network(
        imagePath,
        width: double.infinity,
        height: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => _buildErrorWidget(),
      );
    }

    return Image.asset(
      imagePath,
      width: double.infinity,
      height: double.infinity,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => _buildErrorWidget(),
    );
  }

  Widget _buildErrorWidget() {
    return Container(
      color: Colors.grey[200],
      alignment: Alignment.center,
      child: Text(
        name,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          color: Colors.black87,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 110,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.black, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.12),
              blurRadius: 5,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: _buildImage(),
      ),
    );
  }
}