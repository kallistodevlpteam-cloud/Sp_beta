import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../features/home/screens/labors_screen.dart';
import '../../features/portfolio/models/portfolio_project_model.dart';
import '../models/supplier_model.dart';
import '../models/project_model.dart';
import '../models/order_model.dart';

/// Central Firestore service — all collections accessed through here.
/// Uses the logged-in Firebase Auth UID as the owner scoping key.
/// NO external REST API calls — everything goes through Firestore.
class FirestoreService {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  // ─── Current user shorthand ─────────────────────────────────────────────
  static String? get uid => _auth.currentUser?.uid;

  // ══════════════════════════════════════════════════════════════════════════
  //  USERS collection  (top-level registry)
  // ══════════════════════════════════════════════════════════════════════════
  static CollectionReference<Map<String, dynamic>> get _users =>
      _db.collection('users');

  /// Read the current user's profile document from Firestore.
  static Future<Map<String, dynamic>?> fetchUserProfile() async {
    if (uid == null) return null;
    final doc = await _users.doc(uid).get();
    return doc.exists ? doc.data() : null;
  }

  /// Create or update a user document — accepts explicit uid so it works
  /// immediately after createUserWithEmailAndPassword (before auth state fires).
  static Future<void> upsertUser(Map<String, dynamic> data, {String? explicitUid}) async {
    final id = explicitUid ?? uid;
    if (id == null) return;
    await _users.doc(id).set(data, SetOptions(merge: true));
  }

  // ══════════════════════════════════════════════════════════════════════════
  //  PROFILES sub-collection  (extended role-specific data)
  //  Path: users/{uid}/profiles/{role}
  // ══════════════════════════════════════════════════════════════════════════
  static CollectionReference<Map<String, dynamic>> _profilesOf(String userId) =>
      _users.doc(userId).collection('profiles');

  /// Fetch profile for the given role (FIRM, INDIVIDUAL, LABOUR_CONTRACTOR).
  static Future<Map<String, dynamic>?> fetchProfile(String role) async {
    if (uid == null) return null;
    final doc = await _profilesOf(uid!).doc(role).get();
    return doc.exists ? doc.data() : null;
  }

  /// Save / update extended profile data.
  static Future<void> saveProfile(
    String role,
    Map<String, dynamic> data, {
    String? explicitUid,
  }) async {
    final id = explicitUid ?? uid;
    if (id == null) return;
    await _profilesOf(id).doc(role).set({
      ...data,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
    // Mark isProfileComplete on the top-level user document
    await _users.doc(id).set({'isProfileComplete': true}, SetOptions(merge: true));
  }

  // ══════════════════════════════════════════════════════════════════════════
  //  LABORS collection  (workforce inventory)
  //  Path: users/{uid}/labors/{laborId}
  // ══════════════════════════════════════════════════════════════════════════
  static CollectionReference<Map<String, dynamic>> get _labors =>
      _db.collection('users').doc(uid).collection('labors');

  /// Stream all labors for the current user — used by LaborProvider.
  static Stream<List<Labor>> laborsStream() {
    if (uid == null) return Stream.value([]);
    return _labors.orderBy('createdAt', descending: true).snapshots().map(
      (snap) => snap.docs.map((doc) {
        final d = doc.data();
        return Labor(
          id: doc.id,
          name: d['name'] ?? '',
          phone: d['phone'] ?? '',
          altPhone: d['altPhone'] ?? '',
          location: d['location'] ?? '',
          radius: d['radius'] ?? '',
          skills: List<String>.from(d['skills'] ?? []),
          rate: d['rate'] ?? '',
          joinedYear: d['joinedYear'] ?? '',
          imageUrl: d['imageUrl'] ?? '',
          isActive: d['isActive'] ?? true,
        );
      }).toList(),
    );
  }

  /// Add a new labor — auto-generates Firestore ID.
  static Future<String> addLabor(Labor labor, {double? lat, double? lng}) async {
    if (uid == null) throw Exception('Not authenticated');
    final docRef = await _labors.add({
      'name': labor.name,
      'phone': labor.phone,
      'altPhone': labor.altPhone,
      'location': labor.location,
      'radius': labor.radius,
      'skills': labor.skills,
      'rate': labor.rate,
      'joinedYear': labor.joinedYear,
      'imageUrl': labor.imageUrl,
      'isActive': labor.isActive,
      if (lat != null) 'latitude': lat,
      if (lng != null) 'longitude': lng,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    return docRef.id;
  }

  /// Update an existing labor.
  static Future<void> updateLabor(String id, Labor labor, {double? lat, double? lng}) async {
    if (uid == null) throw Exception('Not authenticated');
    await _labors.doc(id).set({
      'name': labor.name,
      'phone': labor.phone,
      'altPhone': labor.altPhone,
      'location': labor.location,
      'radius': labor.radius,
      'skills': labor.skills,
      'rate': labor.rate,
      'joinedYear': labor.joinedYear,
      'imageUrl': labor.imageUrl,
      'isActive': labor.isActive,
      if (lat != null) 'latitude': lat,
      if (lng != null) 'longitude': lng,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  /// Delete a labor.
  static Future<void> deleteLabor(String id) async {
    if (uid == null) return;
    await _labors.doc(id).delete();
  }

  // ══════════════════════════════════════════════════════════════════════════
  //  PROJECTS collection
  //  Path: users/{uid}/projects/{projectId}
  // ══════════════════════════════════════════════════════════════════════════
  static CollectionReference<Map<String, dynamic>> get _projects =>
      _db.collection('users').doc(uid).collection('projects');

  static Stream<List<Project>> projectsStream() {
    if (uid == null) return Stream.value([]);
    return _projects.orderBy('createdAt', descending: true).snapshots().map(
      (snap) => snap.docs.map((doc) {
        final d = {'id': doc.id, ...doc.data()};
        return Project.fromJson({
          'id': doc.id,
          ...d,
          'createdAt': (d['createdAt'] as Timestamp?)?.toDate().toIso8601String() ?? DateTime.now().toIso8601String(),
          'updatedAt': (d['updatedAt'] as Timestamp?)?.toDate().toIso8601String() ?? DateTime.now().toIso8601String(),
          if (d['dueDate'] is Timestamp) 'dueDate': (d['dueDate'] as Timestamp).toDate().toIso8601String(),
        });
      }).toList(),
    );
  }

  static Future<void> addProject(Map<String, dynamic> data) async {
    if (uid == null) return;
    await _projects.add({
      ...data,
      'ownerId': uid,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  static Future<void> updateProject(String id, Map<String, dynamic> data) async {
    if (uid == null) return;
    await _projects.doc(id).set({
      ...data,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  static Future<void> deleteProject(String id) async {
    if (uid == null) return;
    await _projects.doc(id).delete();
  }

  // ══════════════════════════════════════════════════════════════════════════
  //  PORTFOLIO_PROJECTS sub-collection
  //  Path: users/{uid}/portfolio_projects/{projectId}
  // ══════════════════════════════════════════════════════════════════════════
  static CollectionReference<Map<String, dynamic>> get _portfolio =>
      _db.collection('users').doc(uid).collection('portfolio_projects');

  static Stream<List<PortfolioProject>> portfolioStream() {
    if (uid == null) return Stream.value([]);
    return _portfolio.orderBy('createdAt', descending: true).snapshots().map(
      (snap) => snap.docs.map((doc) {
        final d = doc.data();
        return PortfolioProject(
          id: doc.id,
          title: d['title'] ?? '',
          description: d['description'] ?? '',
          type: d['type'] ?? '',
          location: d['location'] ?? '',
          client: d['client'] ?? '',
          budget: d['budget'] ?? '',
          completionYear: d['completionYear'] ?? '',
          tags: List<String>.from(d['tags'] ?? []),
          imageUrl: d['imageUrl'] ?? '',
          isPremium: d['isPremium'] ?? false,
          startDate: d['startDate'],
          endDate: d['endDate'],
        );
      }).toList(),
    );
  }

  static Future<String> addPortfolioProject(PortfolioProject project) async {
    if (uid == null) throw Exception('Not authenticated');
    final docRef = await _portfolio.add({
      'title': project.title,
      'description': project.description,
      'type': project.type,
      'location': project.location,
      'client': project.client,
      'budget': project.budget,
      'completionYear': project.completionYear,
      'tags': project.tags,
      'imageUrl': project.imageUrl,
      'isPremium': project.isPremium,
      if (project.startDate != null) 'startDate': project.startDate,
      if (project.endDate != null) 'endDate': project.endDate,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    return docRef.id;
  }

  static Future<void> updatePortfolioProject(String id, PortfolioProject project) async {
    if (uid == null) return;
    await _portfolio.doc(id).set({
      'title': project.title,
      'description': project.description,
      'type': project.type,
      'location': project.location,
      'client': project.client,
      'budget': project.budget,
      'completionYear': project.completionYear,
      'tags': project.tags,
      'imageUrl': project.imageUrl,
      'isPremium': project.isPremium,
      if (project.startDate != null) 'startDate': project.startDate,
      if (project.endDate != null) 'endDate': project.endDate,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  static Future<void> deletePortfolioProject(String id) async {
    if (uid == null) return;
    await _portfolio.doc(id).delete();
  }

  // ══════════════════════════════════════════════════════════════════════════
  //  SUPPLIERS collection  (top-level — admin-managed vendor registry)
  //  Path: suppliers/{supplierId}
  // ══════════════════════════════════════════════════════════════════════════
  static CollectionReference<Map<String, dynamic>> get _suppliers =>
      _db.collection('suppliers');

  static Stream<List<Supplier>> suppliersStream() {
    return _suppliers.orderBy('brandName').snapshots().map(
      (snap) => snap.docs.map((doc) {
        final d = {'id': doc.id, ...doc.data()};
        return Supplier.fromJson(d);
      }).toList(),
    );
  }

  static Future<String> addSupplier(Map<String, dynamic> data) async {
    final docRef = await _suppliers.add({
      ...data,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    return docRef.id;
  }

  static Future<void> updateSupplier(String id, Map<String, dynamic> data) async {
    await _suppliers.doc(id).set({
      ...data,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  static Future<void> deleteSupplier(String id) async {
    await _suppliers.doc(id).delete();
  }

  // ══════════════════════════════════════════════════════════════════════════
  //  ORDERS sub-collection  (per-user marketplace orders)
  //  Path: users/{uid}/orders/{orderId}
  // ══════════════════════════════════════════════════════════════════════════
  static CollectionReference<Map<String, dynamic>> get _orders =>
      _db.collection('users').doc(uid).collection('orders');

  static Stream<List<HubOrder>> ordersStream() {
    if (uid == null) return Stream.value([]);
    return _orders.orderBy('createdAt', descending: true).snapshots().map(
      (snap) => snap.docs.map((doc) {
        final d = doc.data();
        return HubOrder(
          id: doc.id,
          projectName: d['projectName'] ?? '',
          orderDate: d['orderDate'] ?? '',
          expectedDate: d['expectedDate'] ?? '',
          totalAmount: d['totalAmount'] ?? '',
          itemCount: d['itemCount'] ?? 0,
          status: d['status'] ?? 'Processing',
          isManualBooking: d['isManualBooking'] ?? true,
        );
      }).toList(),
    );
  }

  static Future<String> addOrder(HubOrder order) async {
    if (uid == null) throw Exception('Not authenticated');
    final docRef = await _orders.add({
      'projectName': order.projectName,
      'orderDate': order.orderDate,
      'expectedDate': order.expectedDate,
      'totalAmount': order.totalAmount,
      'itemCount': order.itemCount,
      'status': order.status,
      'isManualBooking': order.isManualBooking,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    return docRef.id;
  }

  static Future<void> updateOrderStatus(String id, String status) async {
    if (uid == null) return;
    await _orders.doc(id).set({
      'status': status,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
}
