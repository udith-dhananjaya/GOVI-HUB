import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'purchase_request_service.dart';

class FarmerReview {
  const FarmerReview({
    required this.rating,
    required this.comment,
    this.createdAt,
  });

  FarmerReview.fromDocument(
    QueryDocumentSnapshot<Map<String, dynamic>> document,
  ) : rating = document['rating'] as int,
      comment = document['comment'] as String,
      createdAt = (document.data()['createdAt'] as Timestamp?)?.toDate();

  final int rating;
  final String comment;
  final DateTime? createdAt;
}

class TrustService {
  static final instance = TrustService();

  FirebaseFirestore get _db => FirebaseFirestore.instance;
  String get currentUid => FirebaseAuth.instance.currentUser!.uid;

  Stream<List<FarmerReview>> watchReviews(String farmerUid) => _db
      .collection('reviews')
      .where('farmerUid', isEqualTo: farmerUid)
      .snapshots()
      .map(
        (snapshot) => snapshot.docs.map(FarmerReview.fromDocument).toList()
          ..sort(
            (a, b) => (b.createdAt ?? DateTime(0)).compareTo(
              a.createdAt ?? DateTime(0),
            ),
          ),
      );

  Future<bool> review(PurchaseRequest request, int rating, String comment) {
    final customerUid = currentUid;
    if (customerUid != request.customerUid || rating < 1 || rating > 5) {
      throw StateError('Review is not eligible');
    }
    final review = _db.collection('reviews').doc(request.id);
    final purchase = _db.collection('purchaseRequests').doc(request.id);
    return _db.runTransaction((transaction) async {
      final existing = await transaction.get(review);
      if (existing.exists) return false;
      final snapshot = await transaction.get(purchase);
      if (!snapshot.exists ||
          snapshot['customerUid'] != customerUid ||
          snapshot['farmerUid'] != request.farmerUid ||
          snapshot['status'] != RequestStatus.completed.name) {
        throw StateError('Review is not eligible');
      }
      transaction.set(review, {
        'farmerUid': request.farmerUid,
        'rating': rating,
        'comment': comment.trim(),
        'createdAt': FieldValue.serverTimestamp(),
      });
      return true;
    });
  }

  Future<void> report(String targetType, String targetId, String reason) {
    return _db.collection('reports').add({
      'reporterUid': currentUid,
      'targetType': targetType,
      'targetId': targetId,
      'reason': reason.trim(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}
