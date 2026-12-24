import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'product_service.dart';

enum RequestStatus { pending, accepted, rejected, cancelled, completed }

class PurchaseRequest {
  const PurchaseRequest({
    required this.id,
    required this.productId,
    required this.productName,
    required this.farmerUid,
    required this.customerUid,
    required this.unit,
    required this.quantityMilli,
    required this.priceCents,
    required this.message,
    required this.status,
    this.createdAt,
    this.updatedAt,
  });

  PurchaseRequest.fromDocument(DocumentSnapshot<Map<String, dynamic>> snapshot)
    : id = snapshot.id,
      productId = snapshot['productId'] as String,
      productName = snapshot['productName'] as String,
      farmerUid = snapshot['farmerUid'] as String,
      customerUid = snapshot['customerUid'] as String,
      unit = ProductUnit.values.byName(snapshot['unit'] as String),
      quantityMilli = snapshot['quantityMilli'] as int,
      priceCents = snapshot['priceCents'] as int,
      message = snapshot['message'] as String,
      status = RequestStatus.values.byName(snapshot['status'] as String),
      createdAt = (snapshot.data()?['createdAt'] as Timestamp?)?.toDate(),
      updatedAt = (snapshot.data()?['updatedAt'] as Timestamp?)?.toDate();

  final String id;
  final String productId;
  final String productName;
  final String farmerUid;
  final String customerUid;
  final ProductUnit unit;
  final int quantityMilli;
  final int priceCents;
  final String message;
  final RequestStatus status;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  int get totalCents => estimateTotal(priceCents, quantityMilli);
}

int estimateTotal(int priceCents, int quantityMilli) =>
    (priceCents * quantityMilli + 500) ~/ 1000;

class PurchaseRequestService {
  static final instance = PurchaseRequestService();

  FirebaseFirestore get _db => FirebaseFirestore.instance;
  String get uid => FirebaseAuth.instance.currentUser!.uid;
  CollectionReference<Map<String, dynamic>> get _requests =>
      _db.collection('purchaseRequests');

  String newId() => _requests.doc().id;

  CollectionReference<Map<String, dynamic>> get _events =>
      _db.collection('requestNotifications');

  Stream<List<RequestNotification>> watchNotifications() => _events
      .where('recipientUid', isEqualTo: uid)
      .snapshots()
      .map(
        (snapshot) =>
            snapshot.docs.map(RequestNotification.fromDocument).toList()..sort(
              (a, b) => (b.createdAt ?? DateTime(0)).compareTo(
                a.createdAt ?? DateTime(0),
              ),
            ),
      );

  Future<void> markRead(String id) {
    final document = _events.doc(id);
    return _db.runTransaction((transaction) async {
      final snapshot = await transaction.get(document);
      final data = snapshot.data();
      if (data == null || data.containsKey('readAt')) return;
      transaction.update(document, {'readAt': FieldValue.serverTimestamp()});
    });
  }

  void _notify(
    Transaction transaction,
    String id,
    String recipientUid,
    RequestStatus status,
    String productName,
  ) {
    transaction.set(_events.doc('${id}_${status.name}'), {
      'recipientUid': recipientUid,
      'requestId': id,
      'status': status.name,
      'productName': productName,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<List<PurchaseRequest>> watchMine({required bool farmer}) => _requests
      .where(farmer ? 'farmerUid' : 'customerUid', isEqualTo: uid)
      .snapshots()
      .map(
        (event) => event.docs.map(PurchaseRequest.fromDocument).toList()
          ..sort(
            (a, b) => (b.updatedAt ?? DateTime(0)).compareTo(
              a.updatedAt ?? DateTime(0),
            ),
          ),
      );

  Stream<PurchaseRequest?> watch(String id) => _requests
      .doc(id)
      .snapshots()
      .map(
        (snapshot) =>
            snapshot.exists ? PurchaseRequest.fromDocument(snapshot) : null,
      );

  Future<void> submit(String id, Product quoted, int quantity, String message) {
    final customerUid = uid;
    final request = _requests.doc(id);
    final product = _db.collection('products').doc(quoted.id);
    return _db.runTransaction((transaction) async {
      final existing = await transaction.get(request);
      if (existing.exists) {
        if (existing['customerUid'] != customerUid) {
          throw StateError('Request changed');
        }
        return;
      }
      final snapshot = await transaction.get(product);
      if (!snapshot.exists) throw StateError('Product unavailable');
      final actual = Product.fromDocument(snapshot);
      if (!actual.inStock ||
          actual.quantityMilli < quantity ||
          quantity <= 0 ||
          actual.priceCents != quoted.priceCents ||
          actual.unit != quoted.unit ||
          actual.ownerUid == customerUid ||
          (actual.unit == ProductUnit.piece && quantity % 1000 != 0)) {
        throw StateError('Product changed');
      }

      transaction.set(request, {
        'productId': actual.id,
        'productName': actual.name,
        'farmerUid': actual.ownerUid,
        'customerUid': customerUid,
        'unit': actual.unit.name,
        'quantityMilli': quantity,
        'priceCents': actual.priceCents,
        'message': message.trim(),
        'status': RequestStatus.pending.name,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      _notify(
        transaction,
        id,
        actual.ownerUid,
        RequestStatus.pending,
        actual.name,
      );
    });
  }

  Future<void> transition(String requestId, RequestStatus target) {
    final actor = uid;
    final reference = _requests.doc(requestId);
    return _db.runTransaction((transaction) async {
      final snapshot = await transaction.get(reference);
      if (!snapshot.exists) throw StateError('Request unavailable');
      final request = PurchaseRequest.fromDocument(snapshot);
      final isFarmer = request.farmerUid == actor;
      final isCustomer = request.customerUid == actor;
      if (!(isFarmer || isCustomer)) throw StateError('Request owner changed');
      if (request.status == target) return;

      final permitted = switch (target) {
        RequestStatus.accepted || RequestStatus.rejected =>
          isFarmer && request.status == RequestStatus.pending,
        RequestStatus.cancelled =>
          isCustomer && request.status == RequestStatus.pending,
        RequestStatus.completed =>
          isFarmer && request.status == RequestStatus.accepted,
        RequestStatus.pending => false,
      };
      if (!permitted) throw StateError('Request status changed');

      if (target == RequestStatus.accepted) {
        final productRef = _db.collection('products').doc(request.productId);
        final productSnapshot = await transaction.get(productRef);
        if (!productSnapshot.exists) throw StateError('Product unavailable');
        final product = Product.fromDocument(productSnapshot);
        if (!product.inStock ||
            product.quantityMilli < request.quantityMilli ||
            product.unit != request.unit ||
            product.ownerUid != request.farmerUid) {
          throw StateError('Product unavailable');
        }
        transaction.update(productRef, {
          'quantityMilli': product.quantityMilli - request.quantityMilli,
          'stockRequestId': requestId,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }

      transaction.update(reference, {
        'status': target.name,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      final recipient = target == RequestStatus.cancelled
          ? request.farmerUid
          : request.customerUid;
      _notify(transaction, requestId, recipient, target, request.productName);
    });
  }
}

class RequestNotification {
  const RequestNotification({
    required this.id,
    required this.requestId,
    required this.productName,
    required this.status,
    required this.read,
    this.createdAt,
  });

  RequestNotification.fromDocument(
    QueryDocumentSnapshot<Map<String, dynamic>> event,
  ) : id = event.id,
      requestId = event['requestId'] as String,
      productName = event['productName'] as String,
      status = RequestStatus.values.byName(event['status'] as String),
      createdAt = (event.data()['createdAt'] as Timestamp?)?.toDate(),
      read = event.data().containsKey('readAt');

  final String id;
  final String requestId;
  final String productName;
  final RequestStatus status;
  final DateTime? createdAt;
  final bool read;
}
