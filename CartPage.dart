import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../colorcodes.dart';
import '../../common_widgets.dart';
import 'cart_data.dart';

class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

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
                const SizedBox(height: 10),
                // Top Header Row with Back Button and CustomTopBar
                Row(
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
                      child: CustomTopBar(title: 'S h o p p i n g  C a r t'),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                if (user == null)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: customGold[300],
                      border: Border.all(color: Colors.black, width: 1.5),
                      borderRadius: BorderRadius.circular(25),
                    ),
                    child: const Center(
                      child: Text(
                        "Please log in to view your cart.",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  )
                else
                  StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                    stream: CartData.getCartStream(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Padding(
                          padding: EdgeInsets.symmetric(vertical: 40.0),
                          child: Center(
                            child: CircularProgressIndicator(color: Colors.black),
                          ),
                        );
                      }

                      if (snapshot.hasError) {
                        return Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: customGold[300],
                            border: Border.all(color: Colors.black, width: 1.5),
                            borderRadius: BorderRadius.circular(25),
                          ),
                          child: const Center(
                            child: Text(
                              "An error occurred loading your cart.",
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                        );
                      }

                      final docs = snapshot.data?.docs ?? [];

                      if (docs.isEmpty) {
                        return Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: customGold[300],
                            border: Border.all(color: Colors.black, width: 1.5),
                            borderRadius: BorderRadius.circular(25),
                          ),
                          child: const Center(
                            child: Text(
                              "Your cart is currently empty.",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        );
                      }

                      // Dynamic total price calculation
                      final double totalPrice = docs.fold(0.0, (sum, doc) {
                        final data = doc.data();
                        final price = (data['price'] as num?)?.toDouble() ?? 0.0;
                        final quantity = (data['quantity'] as num?)?.toInt() ?? 0;
                        return sum + (price * quantity);
                      });

                      return Column(
                        children: [
                          // Cart Items List
                          ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: docs.length,
                            separatorBuilder: (context, index) =>
                                const SizedBox(height: 12),
                            itemBuilder: (context, index) {
                              final doc = docs[index];
                              final item = doc.data();
                              final docId = doc.id;

                              final price = (item["price"] as num?)?.toDouble() ?? 0.0;
                              final quantity = (item["quantity"] as num?)?.toInt() ?? 1;

                              return Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: customGold[300],
                                  border: Border.all(color: Colors.black, width: 1.5),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      height: 65,
                                      width: 65,
                                      decoration: BoxDecoration(
                                        color: customGold[500],
                                        border: Border.all(
                                          color: Colors.black,
                                          width: 1.5,
                                        ),
                                        borderRadius: BorderRadius.circular(12),
                                        image: DecorationImage(
                                          image: AssetImage(
                                            item["image"] ??
                                                "assets/img/SuperFestSmall.png",
                                          ),
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            item["title"] ?? 'Untitled Item',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            "\$${price.toStringAsFixed(2)} x $quantity",
                                            style: TextStyle(
                                              color: Colors.grey[800],
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          const SizedBox(height: 6),
                                          Row(
                                            children: [
                                              GestureDetector(
                                                onTap: () => CartData.updateQuantity(docId, quantity - 1),
                                                child: const Icon(Icons.remove_circle_outline, size: 20),
                                              ),
                                              Padding(
                                                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                                                child: Text(
                                                  '$quantity',
                                                  style: const TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 14,
                                                  ),
                                                ),
                                              ),
                                              GestureDetector(
                                                onTap: () => CartData.updateQuantity(docId, quantity + 1),
                                                child: const Icon(Icons.add_circle_outline, size: 20),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                    IconButton(
                                      icon: const Icon(
                                        Icons.delete_outline,
                                        color: Colors.red,
                                      ),
                                      onPressed: () => CartData.removeItem(docId),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: 20),

                          // Order Summary Card
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: customGold[400],
                              border: Border.all(color: Colors.black, width: 1.5),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Column(
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text(
                                      "Total Amount:",
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      "\$${totalPrice.toStringAsFixed(2)}",
                                      style: const TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: customGold[600],
                                    foregroundColor: customGray[50],
                                    minimumSize: const Size(double.infinity, 50),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(15),
                                      side: const BorderSide(
                                        color: Colors.black,
                                        width: 1.5,
                                      ),
                                    ),
                                  ),
                                  onPressed: () async {
                                    final currentUid = user.uid;

                                    // Prepare purchase history order details
                                    final now = DateTime.now();
                                    final formattedDate =
                                        "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";

                                    final purchaseData = {
                                      'title': docs.length == 1
                                          ? (docs.first.data()['title'] ?? 'Purchase Item')
                                          : 'Order (${docs.length} items)',
                                      'totalAmount': totalPrice,
                                      'items': docs.map((d) => d.data()).toList(),
                                      'status': 'Completed',
                                      'date': formattedDate,
                                      'createdAt': FieldValue.serverTimestamp(),
                                    };

                                    try {
                                      // 1. Write to 'PurchaseHistory' subcollection
                                      await FirebaseFirestore.instance
                                          .collection('Users')
                                          .doc(currentUid)
                                          .collection('PurchaseHistory')
                                          .add(purchaseData);

                                      // 2. Clear cart
                                      await CartData.clearCart();

                                      // 3. Send Notification to user's notifications subcollection
                                      await FirebaseFirestore.instance
                                          .collection('Users')
                                          .doc(currentUid)
                                          .collection('notifications')
                                          .add({
                                        'title': 'Order Successful!',
                                        'body': 'Your order for \$${totalPrice.toStringAsFixed(2)} has been placed successfully.',
                                        'isRead': false,
                                        'createdAt': FieldValue.serverTimestamp(),
                                      });

                                      if (!context.mounted) return;
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                          content: Text("Order placed successfully!"),
                                        ),
                                      );
                                    } catch (e) {
                                      if (!context.mounted) return;
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text("Checkout failed: $e"),
                                        ),
                                      );
                                    }
                                  },
                                  child: const Text(
                                    "Checkout",
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: const CustomBottomNavBar(selectedIndex: 2),
    );
  }
}