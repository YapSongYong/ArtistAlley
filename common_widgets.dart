import 'package:flutter/material.dart';
import 'colorcodes.dart';
import 'HomePage.dart';
import 'Bookings/BookingPage.dart';
import 'Profile/profilepage.dart';
import '../Shopping/ShopConvention.dart';
import 'notification.dart';

/// Responsive Top Bar matching HomePage theme
class CustomTopBar extends StatelessWidget {
  final String title;
  final bool isHomePage;
  final bool isProfilePage;       // Pass true on any profile sub-screen
  final bool isNotificationsPage; // Pass true on the notifications screen

  const CustomTopBar({
    super.key,
    required this.title,
    this.isHomePage = false,
    this.isProfilePage = false,
    this.isNotificationsPage = false,
  });

  /// Helper widget that renders the glowing, lit-up profile avatar
  Widget _buildLitUpProfileAvatar() {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const RadialGradient(
          colors: [
            Colors.white,
            Color(0xFFFFF59D), // Light yellow bloom
            Colors.amber,      // Outer warm rim
          ],
          stops: [0.2, 0.7, 1.0],
        ),
        border: Border.all(color: Colors.amber.shade200, width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.amberAccent.withOpacity(0.9),
            blurRadius: 8,
            spreadRadius: 2,
          ),
          BoxShadow(
            color: Colors.yellow.withOpacity(0.6),
            blurRadius: 18,
            spreadRadius: 6,
          ),
          BoxShadow(
            color: Colors.orangeAccent.withOpacity(0.35),
            blurRadius: 32,
            spreadRadius: 12,
          ),
        ],
      ),
      child: const Padding(
        padding: EdgeInsets.all(4.0),
        child: Icon(
          Icons.person,
          color: Colors.brown,
          size: 18,
        ),
      ),
    );
  }

  /// Default flat profile avatar
  Widget _buildStandardProfileAvatar() {
    return CircleAvatar(
      radius: 14,
      backgroundColor: Colors.black,
      child: CircleAvatar(
        radius: 12,
        backgroundColor: customGold[500],
        child: const Icon(
          Icons.person,
          color: Colors.black,
          size: 18,
        ),
      ),
    );
  }

  /// Helper widget that renders the glowing, lit-up notification icon
  Widget _buildLitUpNotificationIcon() {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const RadialGradient(
          colors: [
            Colors.white,
            Color(0xFFFFF59D),
            Colors.amber,
          ],
          stops: [0.2, 0.7, 1.0],
        ),
        border: Border.all(color: Colors.amber.shade200, width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.amberAccent.withOpacity(0.9),
            blurRadius: 8,
            spreadRadius: 2,
          ),
          BoxShadow(
            color: Colors.yellow.withOpacity(0.6),
            blurRadius: 18,
            spreadRadius: 6,
          ),
          BoxShadow(
            color: Colors.orangeAccent.withOpacity(0.35),
            blurRadius: 32,
            spreadRadius: 12,
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(6.0),
        child: Icon(
          Icons.notifications_on,
          color: Colors.brown.shade900,
          size: 18,
        ),
      ),
    );
  }

  /// Default standard notification icon
  Widget _buildStandardNotificationIcon() {
    return const Icon(Icons.notifications_on, color: Colors.black);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 60,
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      decoration: BoxDecoration(
        color: customGold[500],
        border: Border.all(
          color: Colors.black,
          width: 1.5,
        ),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Notification Icon & Tap Behavior
          GestureDetector(
            onTap: () {
              if (isNotificationsPage) {
                // If already on notifications page, tapping returns to Home/pops
                if (Navigator.canPop(context)) {
                  Navigator.pop(context);
                } else {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (context) => const HomePage()),
                    (route) => false,
                  );
                }
              } else {
                // Navigate to NotificationsPage from other screens
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const NotificationsPage(),
                  ),
                );
              }
            },
            child: isNotificationsPage
                ? _buildLitUpNotificationIcon()
                : _buildStandardNotificationIcon(),
          ),
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: Colors.black,
            ),
          ),
          // Profile Avatar & Tap Behavior
          GestureDetector(
            onTap: () {
              if (isProfilePage) {
                if (Navigator.canPop(context)) {
                  Navigator.pop(context);
                } else {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (context) => const HomePage()),
                    (route) => false,
                  );
                }
              } else {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ProfilePage()),
                );
              }
            },
            child: isProfilePage
                ? _buildLitUpProfileAvatar()
                : _buildStandardProfileAvatar(),
          ),
        ],
      ),
    );
  }
}

/// Responsive Bottom Navigation Bar anchored cleanly at screen bottom
class CustomBottomNavBar extends StatelessWidget {
  final int selectedIndex;

  const CustomBottomNavBar({
    super.key,
    required this.selectedIndex,
  });

  void _navigateTo(BuildContext context, int index) {
    if (index == selectedIndex) return;

    Widget targetPage;
    switch (index) {
      case 0:
        targetPage = const HomePage();
        break;
      case 1:
        targetPage = const BookingPage();
        break;
      case 2:
        targetPage = const ShopConvention();
        break;
      default:
        targetPage = const HomePage();
    }

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => targetPage),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 60,
      margin: const EdgeInsets.only(left: 20, right: 20, bottom: 16),
      decoration: BoxDecoration(
        border: Border.all(
          color: Colors.black,
          width: 1.5,
        ),
        color: customGold[500],
        borderRadius: const BorderRadius.all(Radius.circular(30)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          // Home Tab
          GestureDetector(
            onTap: () => _navigateTo(context, 0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.home,
                  color: selectedIndex == 0 ? customGray[100] : Colors.black,
                  shadows: selectedIndex == 0
                      ? const [
                          Shadow(
                              blurRadius: 10,
                              color: Colors.black,
                              offset: Offset(0, 0))
                        ]
                      : null,
                ),
                const Text('Home',
                    style:
                        TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          // Bookings Tab
          GestureDetector(
            onTap: () => _navigateTo(context, 1),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.book_rounded,
                  color: selectedIndex == 1 ? customGray[100] : Colors.black,
                  shadows: selectedIndex == 1
                      ? const [
                          Shadow(
                              blurRadius: 10,
                              color: Colors.black,
                              offset: Offset(0, 0))
                        ]
                      : null,
                ),
                const Text('Bookings',
                    style:
                        TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          // Shop Tab
          GestureDetector(
            onTap: () => _navigateTo(context, 2),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.shopping_cart_rounded,
                  color: selectedIndex == 2 ? customGray[100] : Colors.black,
                  shadows: selectedIndex == 2
                      ? const [
                          Shadow(
                              blurRadius: 10,
                              color: Colors.black,
                              offset: Offset(0, 0))
                        ]
                      : null,
                ),
                const Text('Shop',
                    style:
                        TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}