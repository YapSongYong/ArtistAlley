import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../colorcodes.dart';
import 'accountpage.dart';
import 'bookmarks.dart';
import 'history.dart';
import 'fav.dart';
import 'avatars.dart';
import 'avatarselector.dart';
import 'SettingPage.dart';
import 'qrcode.dart'; // Import the QR code page
import '../login/loginpage.dart';
import '../common_widgets.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  // Dynamically retrieve current logged-in user UID
  String get currentUid => FirebaseAuth.instance.currentUser?.uid ?? '';

  Future<void> _handleLogout() async {
    await FirebaseAuth.instance.signOut();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LoginPage()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (currentUid.isEmpty) {
      return Scaffold(
        backgroundColor: customGold[200],
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Column(
              children: const [
                CustomTopBar(
                  title: 'P r o f i l e',
                  isProfilePage: true,
                ),
                Expanded(
                  child: Center(
                    child: Text('Please log in to view your profile.'),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: customGold[200],
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Column(
              children: [
                // Top Bar - behaves consistently to route back to Home when tapped
                const CustomTopBar(
                  title: 'P r o f i l e',
                  isProfilePage: true,
                ),
                const SizedBox(height: 20),

                // Real-time Firestore Stream targeting 'Users' collection
                StreamBuilder<DocumentSnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('Users')
                      .doc(currentUid)
                      .snapshots(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(
                        child: Padding(
                          padding: EdgeInsets.all(32.0),
                          child: CircularProgressIndicator(color: Colors.black),
                        ),
                      );
                    }

                    final userData =
                        snapshot.data?.data() as Map<String, dynamic>? ?? {};

                    final String displayName = userData['fullName'] ??
                        userData['displayName'] ??
                        userData['username'] ??
                        'USERNAME';
                    final String? avatarId = userData['avatarId'];
                    final AvatarModel? selectedAvatar =
                        findAvatarById(avatarId);

                    return Column(
                      children: [
                        // Avatar Display with Edit Badge
                        GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const AvatarPickerPage(),
                              ),
                            );
                          },
                          child: Stack(
                            children: [
                              Container(
                                width: 110,
                                height: 110,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                      color: Colors.black, width: 1.5),
                                  color: customGold[400],
                                  image: selectedAvatar != null
                                      ? DecorationImage(
                                          image: AssetImage(
                                              selectedAvatar.imagePath),
                                          fit: BoxFit.cover,
                                        )
                                      : null,
                                ),
                                child: selectedAvatar == null
                                    ? const Icon(
                                        Icons.person,
                                        size: 55,
                                        color: Colors.black54,
                                      )
                                    : null,
                              ),
                              Positioned(
                                bottom: 0,
                                right: 0,
                                child: Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color: Colors.black,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                        color: Colors.black, width: 1.5),
                                  ),
                                  child: const Icon(
                                    Icons.edit,
                                    size: 16,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),

                        Text(
                          displayName,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            color: Colors.black,
                          ),
                        ),
                        const SizedBox(height: 6),

                        // Interactive Log Out Action
                        GestureDetector(
                          onTap: _handleLogout,
                          child: const Text(
                            "LOG OUT",
                            style: TextStyle(
                              color: Colors.red,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 20),

                // Options Container Card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: customGold[400],
                    border: Border.all(color: Colors.black, width: 1.5),
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: Column(
                    children: [
                      _buildProfileTile(
                        icon: Icons.person_outline,
                        label: "Account Info",
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const AccountPage(),
                            ),
                          );
                        },
                      ),
                      _buildProfileTile(
                        icon: Icons.bookmark_border,
                        label: "Bookmarks",
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const BookmarksPage(),
                          ),
                        ),
                      ),
                      _buildProfileTile(
                        icon: Icons.history,
                        label: "Purchase history",
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const BookingHistoryPage(),
                          ),
                        ),
                      ),
                      _buildProfileTile(
                        icon: Icons.favorite_border,
                        label: "Favourite",
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const FavouritesPage(),
                          ),
                        ),
                      ),
                      _buildProfileTile(
                        icon: Icons.settings,
                        label: "App settings",
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const SettingsPage(),
                          ),
                        ),
                      ),
                      _buildProfileTile(
                        icon: Icons.qr_code,
                        label: "Generate QR Code",
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const QrCodePage(),
                            ),
                          );
                        },
                        isLast: true,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 25),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProfileTile({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool isLast = false,
  }) {
    return Container(
      margin: EdgeInsets.only(bottom: isLast ? 0 : 12),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 50,
          padding: const EdgeInsets.symmetric(horizontal: 15),
          decoration: BoxDecoration(
            color: customGold[300],
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: Colors.black, width: 1.5),
          ),
          child: Row(
            children: [
              Icon(icon, color: Colors.black),
              const SizedBox(width: 15),
              Text(
                label,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}