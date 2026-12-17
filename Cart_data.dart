import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class CartData {
  CartData._();

  static final FirebaseFirestore _db = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  static String? get _uid => _auth.currentUser?.uid;

  /// Unified Firestore Collection Path: Users/{uid}/Cart
  static CollectionReference<Map<String, dynamic>> get _cart {
    final uid = _uid;

    if (uid == null) {
      throw Exception("User not logged in.");
    }

    return _db.collection("Users").doc(uid).collection("Cart");
  }

  /// Listens for real-time cart updates
  static Stream<QuerySnapshot<Map<String, dynamic>>> getCartStream() {
    return _cart.orderBy("createdAt", descending: true).snapshots();
  }

  /// Adds an item or increments its quantity if the exact same item already exists in cart
  static Future<void> addItem(Map<String, dynamic> item) async {
    // Support keys from both event bookings and catalogue merchandise
    final title = item["title"] ?? item["productName"] ?? item["name"] ?? 'Item';
    final price = (item["price"] ?? item["productPrice"] as num?)?.toDouble() ?? 0.0;
    final rawImage = item["image"] ?? item["productImg"] ?? item["productImage"] ?? 'assets/img/SuperFestSmall.png';

    // Check if item with identical title already exists in cart
    final query = await _cart.where("title", isEqualTo: title).limit(1).get();

    if (query.docs.isNotEmpty) {
      final doc = query.docs.first;
      final currentQty = (doc.data()["quantity"] as num?)?.toInt() ?? 0;
      final addedQty = (item["quantity"] as num?)?.toInt() ?? 1;

      await doc.reference.update({
        "quantity": currentQty + addedQty,
        "updatedAt": FieldValue.serverTimestamp(),
      });
    } else {
      await _cart.add({
        "title": title,
        "eventTitle": item["eventTitle"] ?? '',
        "tier": item["tier"] ?? '',
        "price": price,
        "quantity": (item["quantity"] as num?)?.toInt() ?? 1,
        "image": rawImage,
        "date": item["date"] ?? '',
        "location": item["location"] ?? '',
        "category": item["category"] ?? 'Event',
        "vendorName": item["vendorName"] ?? '',
        "vendorDocId": item["vendorDocId"] ?? '',
        "conventionId": item["conventionId"] ?? '',
        "createdAt": FieldValue.serverTimestamp(),
      });
    }
  }

  /// Updates quantity or deletes item if quantity drops to 0 or below
  static Future<void> updateQuantity(String docId, int quantity) async {
    if (quantity <= 0) {
      await removeItem(docId);
      return;
    }

    await _cart.doc(docId).update({
      "quantity": quantity,
      "updatedAt": FieldValue.serverTimestamp(),
    });
  }

  /// Deletes a specific item from cart
  static Future<void> removeItem(String docId) async {
    await _cart.doc(docId).delete();
  }

  /// Clears all items in the user's cart (used at Checkout)
  static Future<void> clearCart() async {
    final docs = await _cart.get();
    if (docs.docs.isEmpty) return;

    final batch = _db.batch();
    for (final doc in docs.docs) {
      batch.delete(doc.reference);
    }

    await batch.commit();
  }
}