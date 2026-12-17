import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:mad_group_project/Bookings/BookingDescription.dart';
import '../colorcodes.dart';
import '../common_widgets.dart';

class BookmarksPage extends StatefulWidget {
  const BookmarksPage({super.key});

  @override
  State<BookmarksPage> createState() => _BookmarksPageState();
}

class _BookmarksPageState extends State<BookmarksPage> {
  // Get current user ID dynamically
  String get currentUid => FirebaseAuth.instance.currentUser?.uid ?? '';

  /// Remove a bookmark from Firestore
  Future<void> _removeBookmark(String bookmarkId) async {
    if (currentUid.isEmpty) return;

    await FirebaseFirestore.instance
        .collection('Users')
        .doc(currentUid)
        .collection('Bookmarks')
        .doc(bookmarkId)
        .delete();

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Bookmark removed'),
        duration: Duration(seconds: 2),
      ),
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
              children: [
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
                        title: 'B o o k m a r k s',
                        isProfilePage: true,
                      ),
                    ),
                  ],
                ),
                const Expanded(
                  child: Center(
                    child: Text('Please log in to view your bookmarks.'),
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
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Top Row: Back button paired with CustomTopBar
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
                        title: 'B o o k m a r k s',
                        isProfilePage: true,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Real-time listener pointing directly to Users/{uid}/Bookmarks
                StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('Users')
                      .doc(currentUid)
                      .collection('Bookmarks')
                      .orderBy('createdAt', descending: true)
                      .snapshots(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(
                        child: Padding(
                          padding: EdgeInsets.all(32.0),
                          child: CircularProgressIndicator(),
                        ),
                      );
                    }

                    if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.only(top: 80.0),
                          child: Text(
                            'No bookmarks saved yet.',
                            style: TextStyle(
                              fontSize: 18,
                              color: customGold[800],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      );
                    }

                    final bookmarkDocs = snapshot.data!.docs;

                    return Column(
                      children: bookmarkDocs.map((doc) {
                        final data = doc.data() as Map<String, dynamic>;
                        final String docId = doc.id;

                        final Map<String, String> bookData = {
                          "id": docId,
                          "title": data['title'] ?? 'Untitled',
                          "image": data['image'] ?? '',
                          "description": data['description'] ?? '',
                          "date": data['date'] ?? '',
                          "location": data['location'] ?? '',
                          "category": data['category'] ?? 'Event',
                        };

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 16.0),
                          child: GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => Bookingdescription(
                                    descriptionBook: bookData,
                                  ),
                                ),
                              );
                            },
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.black, width: 1.5),
                                color: customGold[300],
                                borderRadius: const BorderRadius.all(Radius.circular(30)),
                              ),
                              child: Column(
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          bookData['title']!,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                          ),
                                        ),
                                      ),
                                      GestureDetector(
                                        onTap: () => _removeBookmark(docId),
                                        child: Icon(
                                          Icons.bookmark,
                                          color: customBlue[400],
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      border: Border.all(color: Colors.black, width: 1.5),
                                      color: customGold[200],
                                      borderRadius: const BorderRadius.all(Radius.circular(20)),
                                    ),
                                    child: Row(
                                      children: [
                                        if (bookData['image']!.isNotEmpty)
                                          Container(
                                            height: 75,
                                            width: 75,
                                            decoration: BoxDecoration(
                                              border: Border.all(color: Colors.black, width: 1.5),
                                              image: DecorationImage(
                                                image: AssetImage(bookData['image']!),
                                                fit: BoxFit.cover,
                                              ),
                                              borderRadius: const BorderRadius.all(
                                                Radius.circular(15),
                                              ),
                                            ),
                                          ),
                                        const SizedBox(width: 15),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              if (bookData['date']!.isNotEmpty)
                                                Text(
                                                  bookData['date']!,
                                                  style: const TextStyle(fontWeight: FontWeight.w600),
                                                ),
                                              const SizedBox(height: 4),
                                              if (bookData['location']!.isNotEmpty)
                                                Text('Location: ${bookData['location']}'),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}