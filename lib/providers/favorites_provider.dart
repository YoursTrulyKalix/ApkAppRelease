import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class FavoritesProvider with ChangeNotifier {
  List<String> _favoriteIds = []; // List of product IDs

  List<String> get favoriteIds => _favoriteIds;

  String? _userId;
  StreamSubscription? _authSubscription;

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  FavoritesProvider() {
    print('FavoritesProvider created.');
  }

  void initializeAuthListener() {
    print('FavoritesProvider auth listener initialized');
    _authSubscription = _auth.authStateChanges().listen((User? user) {
      if (user == null) {
        print('User logged out, clearing favorites.');
        _userId = null;
        _favoriteIds = [];
      } else {
        print('User logged in: ${user.uid}. Fetching favorites...');
        _userId = user.uid;
        _fetchFavorites();
      }
      notifyListeners();
    });
  }

  Future<void> _fetchFavorites() async {
    if (_userId == null) return;

    try {
      final doc = await _firestore.collection('userFavorites').doc(_userId).get();

      if (doc.exists && doc.data()!['favoriteIds'] != null) {
        final List<dynamic> favData = doc.data()!['favoriteIds'];
        _favoriteIds = favData.cast<String>();
        print('Favorites fetched: ${_favoriteIds.length} items');
      } else {
        _favoriteIds = [];
      }
    } catch (e) {
      print('Error fetching favorites: $e');
      _favoriteIds = [];
    }
    notifyListeners();
  }

  Future<void> _saveFavorites() async {
    if (_userId == null) return;

    try {
      await _firestore.collection('userFavorites').doc(_userId).set({
        'favoriteIds': _favoriteIds,
      });
      print('Favorites saved to Firestore');
    } catch (e) {
      print('Error saving favorites: $e');
    }
  }

  bool isFavorite(String productId) {
    return _favoriteIds.contains(productId);
  }

  void toggleFavorite(String productId) {
    if (_favoriteIds.contains(productId)) {
      _favoriteIds.remove(productId);
    } else {
      _favoriteIds.add(productId);
    }
    _saveFavorites();
    notifyListeners();
  }

  Future<void> clearAllFavorites() async {
    _favoriteIds.clear();
    await _saveFavorites();
    notifyListeners();
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }
}