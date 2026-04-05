import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/wallet_model.dart';
import 'hive_service.dart';

class WalletService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? get _userId => _auth.currentUser?.uid;

  // Add wallet
  Future<void> addWallet(WalletModel wallet) async {
    if (_userId == null) throw Exception('User not logged in');

    final box = HiveService.getWalletBox();
    await box.put(wallet.id, wallet);

    try {
      await _firestore
          .collection('users')
          .doc(_userId)
          .collection('wallets')
          .doc(wallet.id)
          .set(wallet.toJson());
      print('✅ Wallet saved to Firestore');
    } catch (e) {
      print('❌ Error saving wallet to Firestore: $e');
    }
  }

  // Update wallet
  Future<void> updateWallet(WalletModel wallet) async {
    if (_userId == null) throw Exception('User not logged in');

    final box = HiveService.getWalletBox();
    await box.put(wallet.id, wallet);

    try {
      await _firestore
          .collection('users')
          .doc(_userId)
          .collection('wallets')
          .doc(wallet.id)
          .update(wallet.toJson());
      print('✅ Wallet updated in Firestore');
    } catch (e) {
      print('❌ Error updating wallet in Firestore: $e');
    }
  }

  // Delete wallet
  Future<void> deleteWallet(String walletId) async {
    if (_userId == null) throw Exception('User not logged in');

    final box = HiveService.getWalletBox();
    await box.delete(walletId);

    try {
      await _firestore
          .collection('users')
          .doc(_userId)
          .collection('wallets')
          .doc(walletId)
          .delete();
      print('✅ Wallet deleted from Firestore');
    } catch (e) {
      print('❌ Error deleting wallet from Firestore: $e');
    }
  }

  // Get all wallets
  List<WalletModel> getAllWallets() {
    final box = HiveService.getWalletBox();
    return box.values.where((w) => w.userId == _userId).toList();
  }

  // Get wallet by id
  WalletModel? getWalletById(String walletId) {
    final box = HiveService.getWalletBox();
    return box.get(walletId);
  }

  // Sync from Firestore
  Future<void> syncFromFirestore() async {
    if (_userId == null) return;

    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(_userId)
          .collection('wallets')
          .get();

      final box = HiveService.getWalletBox();
      for (var doc in snapshot.docs) {
        final wallet = WalletModel.fromJson(doc.data());
        await box.put(wallet.id, wallet);
      }
      print('✅ Wallets synced from Firestore');
    } catch (e) {
      print('❌ Error syncing wallets from Firestore: $e');
    }
  }

  // Update wallet balance
  Future<void> updateWalletBalance(String walletId, double amount) async {
    final wallet = getWalletById(walletId);
    if (wallet == null) return;

    wallet.balance += amount;
    await updateWallet(wallet);
  }

  // Get total balance across all wallets
  double getTotalBalance() {
    final wallets = getAllWallets();
    return wallets.fold(0.0, (sum, wallet) => sum + wallet.balance);
  }
}
