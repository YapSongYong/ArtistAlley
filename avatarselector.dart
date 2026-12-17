import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../colorcodes.dart';
import 'avatars.dart';
import '../common_widgets.dart';

class AvatarPickerPage extends StatefulWidget {
  const AvatarPickerPage({super.key});

  @override
  State<AvatarPickerPage> createState() => _AvatarPickerPageState();
}

class _AvatarPickerPageState extends State<AvatarPickerPage> {
  String? selectedAvatarId;

  // Get logged in user UID
  String get currentUid => FirebaseAuth.instance.currentUser?.uid ?? '';

  @override
  void initState() {
    super.initState();
    _loadCurrentAvatar();
  }

  // Fetch the current avatar selection when opening page
  Future<void> _loadCurrentAvatar() async {
    if (currentUid.isEmpty) return;

    try {
      final doc = await FirebaseFirestore.instance
          .collection('Users')
          .doc(currentUid)
          .get();

      if (doc.exists && mounted) {
        setState(() {
          selectedAvatarId = doc.data()?['avatarId'];
        });
      }
    } catch (e) {
      debugPrint('Error loading avatar: $e');
    }
  }

  // Save selected avatarId to 'Users' collection in Firestore
  Future<void> saveAvatar(String id) async {
    if (currentUid.isEmpty) return;

    setState(() {
      selectedAvatarId = id;
    });

    try {
      await FirebaseFirestore.instance
          .collection('Users')
          .doc(currentUid)
          .set({
        'avatarId': id,
      }, SetOptions(merge: true)); // Safely merges with existing profile data

      if (mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update avatar: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: customGold[200],
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Column(
              children: [
                // Top Bar with Back Button
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black),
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
                        title: 'C h o o s e  A v a t a r',
                        isProfilePage: true,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: appAvatars.length,
                  itemBuilder: (context, index) {
                    final avatar = appAvatars[index];
                    final isSelected = selectedAvatarId == avatar.id;

                    return GestureDetector(
                      onTap: () => saveAvatar(avatar.id),
                      child: Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isSelected ? Colors.black : Colors.black45,
                            width: isSelected ? 3.5 : 1.5,
                          ),
                          color: customGold[400],
                        ),
                        child: CircleAvatar(
                          backgroundImage: AssetImage(avatar.imagePath),
                          backgroundColor: Colors.transparent,
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}