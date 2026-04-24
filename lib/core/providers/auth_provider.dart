import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import '../models/user_model.dart';
import '../firebase/firestore_service.dart';

class AuthProvider extends ChangeNotifier {
  final fb.FirebaseAuth _fbAuth = fb.FirebaseAuth.instance;

  User? _user;
  bool _isLoading = false;
  Map<String, dynamic>? _profileData;
  String? _error;

  User? get user => _user;
  bool get isLoading => _isLoading;
  Map<String, dynamic>? get profileData => _profileData;
  bool get isAuthenticated => _fbAuth.currentUser != null;
  String? get error => _error;

  AuthProvider() {
    // Listen to Firebase Auth state changes — auto login/logout
    _fbAuth.authStateChanges().listen(_onAuthStateChanged);
  }

  Future<void> _onAuthStateChanged(fb.User? fbUser) async {
    if (fbUser == null) {
      _user = null;
      _profileData = null;
    } else {
      await _syncUserFromFirestore(fbUser);
    }
    notifyListeners();
  }

  Future<void> _syncUserFromFirestore(fb.User fbUser) async {
    final data = await FirestoreService.fetchUserProfile();
    if (data != null) {
      final role = data['role'] ?? 'INDIVIDUAL';
      _user = User(
        id: fbUser.uid,
        email: fbUser.email ?? '',
        fullName: data['fullName'] ?? fbUser.displayName,
        role: role,
        isProfileComplete: data['isProfileComplete'] ?? false,
        avatarUrl: data['avatarUrl'],
      );

      // Merge the role-specific profile sub-document (address, latitude,
      // longitude, radius, etc.) into _profileData so the profile screen
      // can display all fields including the map.
      final roleProfile = await FirestoreService.fetchProfile(role);
      _profileData = {
        ...data,
        if (roleProfile != null) ...roleProfile,
      };
    } else {
      // First time — seed minimal user doc
      _user = User(
        id: fbUser.uid,
        email: fbUser.email ?? '',
        fullName: fbUser.displayName,
        role: 'INDIVIDUAL',
        isProfileComplete: false,
      );
      await FirestoreService.upsertUser(_user!.toJson());
    }
  }

  // ─── Login ───────────────────────────────────────────────────────────────
  Future<Map<String, dynamic>> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final cred = await _fbAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      // Sync immediately so _user.role is populated before the caller reads it.
      // (authStateChanges fires async; without this the role would be null.)
      await _syncUserFromFirestore(cred.user!);
      _isLoading = false;
      notifyListeners();
      return {'success': true, 'role': _user?.role ?? 'INDIVIDUAL'};
    } on fb.FirebaseAuthException catch (e) {
      _error = _friendlyError(e.code);
      _isLoading = false;
      notifyListeners();
      return {'success': false, 'error': _error};
    }
  }

  // ─── Register ────────────────────────────────────────────────────────────
  Future<Map<String, dynamic>> register(String email, String password, String role) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final cred = await _fbAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      final newUid = cred.user!.uid;

      // Write user doc immediately using the explicit uid from the credential.
      // We cannot rely on FirebaseAuth.instance.currentUser here because the
      // authStateChanges stream fires asynchronously and uid getter may be null.
      await FirestoreService.upsertUser({
        'id': newUid,
        'email': email,
        'role': role,
        'isProfileComplete': false,
        'fullName': null,
        'avatarUrl': null,
        'createdAt': DateTime.now().toIso8601String(),
      }, explicitUid: newUid);

      _isLoading = false;
      notifyListeners();
      // Return uid so registerAndOnboard can pass it to saveProfile
      return {'success': true, 'uid': newUid};
    } on fb.FirebaseAuthException catch (e) {
      _error = _friendlyError(e.code);
      _isLoading = false;
      notifyListeners();
      return {'success': false, 'error': _error};
    }
  }

  // ─── Register + Onboard (used by all 3 signup screens) ───────────────────
  /// Accepts the full data map that the signup screens build.
  /// Required keys: 'email', 'password', 'role'
  /// All other keys are saved to the profile sub-document.
  Future<Map<String, dynamic>> registerAndOnboard(Map<String, dynamic> data) async {
    final email = data['email']?.toString() ?? '';
    final password = data['password']?.toString() ?? '';
    final role = data['role']?.toString() ?? 'INDIVIDUAL';

    // Step 1: Create Firebase Auth account + user doc
    final regResult = await register(email, password, role);
    if (!regResult['success']) return regResult;

    // Use the uid returned directly from the credential — guaranteed non-null
    final registeredUid = regResult['uid'] as String;

    // Step 2: Save extended profile data to Firestore using explicit uid
    final profileData = Map<String, dynamic>.from(data)
      ..remove('email')
      ..remove('password');

    return await saveProfile(role, profileData, explicitUid: registeredUid);
  }

  // ─── Save Profile (onboarding / edit) ────────────────────────────────────
  Future<Map<String, dynamic>> saveProfile(
    String role,
    Map<String, dynamic> data, {
    String? explicitUid,
  }) async {
    _isLoading = true;
    notifyListeners();
    try {
      await FirestoreService.saveProfile(role, data, explicitUid: explicitUid);
      // Update top-level display name
      final name = data['fullName'] ?? data['contractorName'] ?? data['organisationName'] ?? data['orgName'];
      if (name != null) {
        await FirestoreService.upsertUser(
          {'fullName': name},
          explicitUid: explicitUid,
        );
      }
      // Re-sync only if uid is already available (post-auth state change)
      final fbUser = _fbAuth.currentUser;
      if (fbUser != null) await _syncUserFromFirestore(fbUser);
      _isLoading = false;
      notifyListeners();
      return {'success': true};
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return {'success': false, 'error': _error};
    }
  }

  // ─── Fetch full profile from Firestore ───────────────────────────────────
  Future<void> fetchProfile() async {
    _isLoading = true;
    notifyListeners();
    try {
      final fbUser = _fbAuth.currentUser;
      if (fbUser != null) await _syncUserFromFirestore(fbUser);
    } catch (e) {
      _error = e.toString();
    }
    _isLoading = false;
    notifyListeners();
  }

  // ─── Update profile ───────────────────────────────────────────────────────
  Future<Map<String, dynamic>> updateProfile(Map<String, dynamic> data) async {
    _isLoading = true;
    notifyListeners();
    try {
      final role = _user?.role ?? 'INDIVIDUAL';
      await FirestoreService.saveProfile(role, data);
      await FirestoreService.upsertUser({
        if (data['fullName'] != null) 'fullName': data['fullName'],
        if (data['avatarUrl'] != null) 'avatarUrl': data['avatarUrl'],
      });
      final fbUser = _fbAuth.currentUser;
      if (fbUser != null) await _syncUserFromFirestore(fbUser);
      _isLoading = false;
      notifyListeners();
      return {'success': true};
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return {'success': false, 'error': _error};
    }
  }

  // ─── Logout ───────────────────────────────────────────────────────────────
  Future<void> logout() async {
    await _fbAuth.signOut();
    _user = null;
    _profileData = null;
    notifyListeners();
  }

  // ─── Forgot password ──────────────────────────────────────────────────────
  Future<Map<String, dynamic>> sendPasswordReset(String email) async {
    try {
      await _fbAuth.sendPasswordResetEmail(email: email);
      return {'success': true};
    } on fb.FirebaseAuthException catch (e) {
      return {'success': false, 'error': _friendlyError(e.code)};
    }
  }

  String _friendlyError(String code) {
    switch (code) {
      case 'user-not-found': return 'No account found with this email.';
      case 'wrong-password': return 'Incorrect password.';
      case 'email-already-in-use': return 'This email is already registered.';
      case 'weak-password': return 'Password must be at least 6 characters.';
      case 'invalid-email': return 'Please enter a valid email address.';
      case 'too-many-requests': return 'Too many attempts. Please try again later.';
      default: return 'Authentication failed. Please try again.';
    }
  }
}
