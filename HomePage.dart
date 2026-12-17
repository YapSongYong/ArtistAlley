import 'package:carousel_slider/carousel_slider.dart'; //[cite: 11]
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; //[cite: 11]
import 'colorcodes.dart'; //[cite: 17]
import 'common_widgets.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int currentIndex = 0; //[cite: 11]

  final List<String> images = [
    "assets/img/SuperFest.png",
    "assets/img/AfaCon.png",
  ]; //[cite: 11]

  final List<String> titles = [
    "Creators Super Fest 2026",
    "AFA SG 2026",
  ]; //[cite: 11]

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: customGold[200], //[cite: 11, 17]
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Top Bar[cite: 11]
                const CustomTopBar(
                  title: 'H o m e p a g e', //[cite: 11]
                  isHomePage: true,
                ),
                const SizedBox(height: 16),

                // Upcoming Conventions Header[cite: 11]
                const Text(
                  'Upcoming Conventions', //[cite: 11]
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 12),

                // Carousel Banner[cite: 11]
                Container(
                  height: 175,
                  decoration: BoxDecoration(
                    color: customGold[600], //[cite: 11, 17]
                    border: Border.all(color: Colors.black, width: 1.5), //[cite: 11]
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(30.0), //[cite: 11]
                      topRight: Radius.circular(30.0), //[cite: 11]
                    ),
                  ),
                  child: CarouselSlider(
                    items: images.map((image) {
                      return Image.asset(image, width: double.infinity, fit: BoxFit.cover); //[cite: 11]
                    }).toList(),
                    options: CarouselOptions(
                      autoPlay: true, //[cite: 11]
                      onPageChanged: (index, reason) {
                        setState(() {
                          currentIndex = index; //[cite: 11]
                        });
                      },
                      autoPlayInterval: const Duration(seconds: 5), //[cite: 11]
                      enlargeCenterPage: true, //[cite: 11]
                      viewportFraction: 0.9,
                    ),
                  ),
                ),
                // Carousel Subtitle Label[cite: 11]
                Container(
                  height: 35,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.black, width: 1.5), //[cite: 11]
                    color: customGold[300], //[cite: 11, 17]
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(30.0), //[cite: 11]
                      bottomRight: Radius.circular(30.0), //[cite: 11]
                    ),
                  ),
                  child: Center(
                    child: Text(
                      titles[currentIndex], //[cite: 11]
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500), //[cite: 11]
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Announcements Container[cite: 11]
                Container(
                  height: 260,
                  padding: const EdgeInsets.all(12.0),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.black, width: 1.5), //[cite: 11]
                    color: customGold[300], //[cite: 11, 17]
                    borderRadius: const BorderRadius.all(Radius.circular(30)), //[cite: 11]
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'Announcements', //[cite: 11]
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900), //[cite: 11]
                      ),
                      const SizedBox(height: 8),
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.black, width: 1.5), //[cite: 11]
                            color: customGold[200], //[cite: 11, 17]
                            borderRadius: const BorderRadius.all(Radius.circular(20)), //[cite: 11]
                          ),
                          child: StreamBuilder<QuerySnapshot>(
                            stream: FirebaseFirestore.instance
                                .collection("announcements")
                                .snapshots(), //[cite: 11]
                            builder: (context, snapshot) {
                              if (snapshot.connectionState == ConnectionState.waiting) {
                                return const Center(child: CircularProgressIndicator()); //[cite: 11]
                              }
                              if (snapshot.hasError) {
                                return const Center(child: Text("Something went wrong.")); //[cite: 11]
                              }
                              final announcements = snapshot.data?.docs ?? []; //[cite: 11]
                              if (announcements.isEmpty) {
                                return const Center(
                                  child: Text(
                                    "There are currently no announcements.\nStay tuned!", //[cite: 11]
                                    textAlign: TextAlign.center,
                                  ),
                                );
                              }
                              return ListView.builder(
                                itemCount: announcements.length, //[cite: 11]
                                itemBuilder: (context, index) {
                                  final data = announcements[index].data() as Map<String, dynamic>; //[cite: 11]
                                  return ListTile(
                                    title: Text(data["title"] ?? "", style: const TextStyle(fontWeight: FontWeight.bold)), //[cite: 11]
                                    subtitle: Text(data["message"] ?? ""), //[cite: 11]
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
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: const CustomBottomNavBar(selectedIndex: 0), // Anchored navigation bar[cite: 11]
    );
  }
}