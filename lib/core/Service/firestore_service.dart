import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:e_learning/Model/UserModel/user_model.dart';
import 'package:e_learning/Model/history_video_model.dart';
import 'package:e_learning/Model/publish_history_model.dart';

/// App config doc ID in Firestore (appInfo collection).
const String kAppInfoDocId = 'uCugH1yqhaoKtmFTTf0z';

/// App config from Firebase appInfo doc (SMTP, Stripe, APIs).
class AppInfoConfig {
  final String? email;
  final String? appPassword;
  final String? appName;
  final String? elevenlabApi;
  final String? wishperApi;
  final String? stripePublishableKey;
  final String? stripeSecretKey;

  AppInfoConfig({
    this.email,
    this.appPassword,
    this.appName,
    this.elevenlabApi,
    this.wishperApi,
    this.stripePublishableKey,
    this.stripeSecretKey,
  });

  factory AppInfoConfig.fromMap(Map<String, dynamic>? data) {
    if (data == null) return AppInfoConfig();
    String? _str(dynamic v) => v == null ? null : v.toString().trim();
    String? _get(String primary, [List<String>? fallbacks]) {
      final v = data[primary];
      if (v != null && v.toString().trim().isNotEmpty) return _str(v);
      for (final k in fallbacks ?? []) {
        final f = data[k];
        if (f != null && f.toString().trim().isNotEmpty) return _str(f);
      }
      return null;
    }
    // Normalize key for matching: lowercase, remove _ and spaces
    String norm(String k) => k.toLowerCase().replaceAll(RegExp(r'[\s_]'), '');
    // Find first key that normalizes to target (e.g. "email", "stripepublishablekey")
    String? _findKey(String target) {
      for (final k in data.keys) {
        if (norm(k) == target) return k;
      }
      return null;
    }
    String? _getByNormalized(String target) {
      final key = _findKey(target);
      if (key == null) return null;
      final v = data[key];
      return (v != null && v.toString().trim().isNotEmpty) ? _str(v) : null;
    }
    // email: exact + fallbacks + any key that normalizes to "email"
    String? emailVal = _get('email', ['Email', 'senderEmail', 'mail', 'userEmail']);
    emailVal ??= _getByNormalized('email');
    // stripePublishableKey: exact + fallbacks + normalized + any key with "publishable" (not "secret")
    String? pkVal = _get('stripePublishableKey', [
      'stripePublishablekey',
      'stripe_publishable_key',
      'publishableKey',
      'StripePublishableKey',
      'publishable_key',
    ]);
    pkVal ??= _getByNormalized('stripepublishablekey');
    if (pkVal == null) {
      for (final k in data.keys) {
        final n = norm(k);
        if (n.contains('publishable') && !n.contains('secret')) {
          final v = data[k];
          if (v != null && v.toString().trim().isNotEmpty) {
            pkVal = _str(v);
            break;
          }
        }
      }
    }
    return AppInfoConfig(
      email: emailVal,
      appPassword: _get('appPassword', ['app_password', 'appPassword']),
      appName: _get('appName', ['app_name']),
      elevenlabApi: _get('elevenlabApi', ['elevenLabApi', 'elevenlab_api']),
      wishperApi: _get('wishperApi', ['whisperApi', 'whisper_api']),
      stripePublishableKey: pkVal,
      stripeSecretKey: _get('stripeSecretKey', ['stripeSecretkey', 'stripe_secret_key']),
    );
  }
}

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Fetch app config from Firestore appInfo/{docId}.
  /// Keys: stripePublishableKey, stripeSecretKey, appPassword, elevenlabApi, email, wishperApi, appName
  Future<AppInfoConfig> getAppInfo() async {
    try {
      final doc = await _db.collection('appInfo').doc(kAppInfoDocId).get();
      if (!doc.exists) {
        print('❌ appInfo doc not found: appInfo/$kAppInfoDocId');
        return AppInfoConfig();
      }
      final raw = doc.data();
      if (raw != null) {
        final keys = raw.keys.toList()..sort();
        print('📋 appInfo doc keys (exact in Firestore): $keys');
      }
      final cfg = AppInfoConfig.fromMap(raw);
      debugPrint('✅ appInfo loaded: email=${cfg.email != null ? "ok" : "null"} '
          'stripePk=${cfg.stripePublishableKey != null ? "ok" : "null"} '
          'stripeSk=${cfg.stripeSecretKey != null ? "ok" : "null"} '
          'elevenlab=${cfg.elevenlabApi != null ? "ok" : "null"} '
          'wishper=${cfg.wishperApi != null ? "ok" : "null"} '
          'appPassword=${cfg.appPassword != null ? "ok" : "null"}');
      return cfg;
    } catch (e, st) {
      print('❌ Error loading appInfo: $e');
      print(st);
      return AppInfoConfig();
    }
  }

  // ── Create User in Firestore ──
  Future<void> createUser(UserModel user) async {
    try {
      await _db.collection('users').doc(user.uid).set(user.toMap());
      print('✅ User created in Firestore: ${user.email}');
    } catch (e) {
      print('❌ Error creating user: $e');
      rethrow;
    }
  }

  // ── Get User from Firestore ──
  Future<UserModel?> getUser(String uid) async {
    try {
      DocumentSnapshot doc = await _db.collection('users').doc(uid).get();
      if (doc.exists) {
        return UserModel.fromMap(doc.data() as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      print('❌ Error getting user: $e');
      return null;
    }
  }

  // ── Update User ──
  Future<void> updateUser(String uid, Map<String, dynamic> data) async {
    try {
      await _db.collection('users').doc(uid).update(data);
      print('✅ User updated');
    } catch (e) {
      print('❌ Error updating user: $e');
      rethrow;
    }
  }

  // ── Publish usage (Free: 5/month, Paid: 50/month) ──
  static const freePublishLimit = 5;
  static const paidPublishLimit = 50;

  Future<int> getPublishCountThisMonth(String userId) async {
    try {
      final doc = await _db.collection('users').doc(userId).get();
      final data = doc.data();
      if (data == null) return 0;
      final month = (data['publishMonth'] as String? ?? '');
      final now = DateTime.now();
      final currentMonth = '${now.year}-${now.month.toString().padLeft(2, '0')}';
      if (month != currentMonth) return 0;
      return (data['publishCount'] as num?)?.toInt() ?? 0;
    } catch (e) {
      return 0;
    }
  }

  Future<bool> incrementPublishCount(String userId, bool isPremium) async {
    try {
      final now = DateTime.now();
      final currentMonth = '${now.year}-${now.month.toString().padLeft(2, '0')}';
      final doc = await _db.collection('users').doc(userId).get();
      final data = doc.data() ?? {};
      final month = data['publishMonth'] as String? ?? '';
      int count = month == currentMonth
          ? ((data['publishCount'] as num?)?.toInt() ?? 0)
          : 0;
      count++;
      await _db.collection('users').doc(userId).set({
        ...data,
        'publishCount': count,
        'publishMonth': currentMonth,
      }, SetOptions(merge: true));
      return true;
    } catch (e) {
      return false;
    }
  }

  // ── Extra publish credits (IAP add-on): users/{uid}.extraPublishCredits ──
  Future<int> getExtraPublishCredits(String userId) async {
    try {
      final doc = await _db.collection('users').doc(userId).get();
      final data = doc.data();
      return (data?['extraPublishCredits'] as num?)?.toInt() ?? 0;
    } catch (e) {
      return 0;
    }
  }

  /// Consume one extra credit (when user is over monthly limit). Returns true if consumed.
  Future<bool> consumePublishCredit(String userId) async {
    try {
      final doc = await _db.collection('users').doc(userId).get();
      final data = doc.data() ?? {};
      int credits = (data['extraPublishCredits'] as num?)?.toInt() ?? 0;
      if (credits <= 0) return false;
      credits--;
      await _db.collection('users').doc(userId).set({
        ...data,
        'extraPublishCredits': credits,
      }, SetOptions(merge: true));
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Add extra publish credits (e.g. after IAP purchase).
  Future<void> addPublishCredits(String userId, int count) async {
    if (count <= 0) return;
    try {
      final doc = await _db.collection('users').doc(userId).get();
      final data = doc.data() ?? {};
      int credits = (data['extraPublishCredits'] as num?)?.toInt() ?? 0;
      credits += count;
      await _db.collection('users').doc(userId).set({
        ...data,
        'extraPublishCredits': credits,
      }, SetOptions(merge: true));
    } catch (e) {
      rethrow;
    }
  }

  // ── Update Premium Status and subscription type (monthly/yearly) ──
  Future<void> updatePremiumStatus(
    String uid,
    bool isPremium, {
    String? subscriptionType,
  }) async {
    try {
      final data = <String, dynamic>{'isPremium': isPremium};
      if (subscriptionType != null) {
        data['subscriptionType'] = subscriptionType;
      }
      await _db.collection('users').doc(uid).update(data);
      print('✅ Premium status updated');
    } catch (e) {
      print('❌ Error updating premium: $e');
      rethrow;
    }
  }

  // ── Update block status (isBlocked = true → user cannot login) ──
  Future<void> updateBlockStatus(String uid, bool isBlocked) async {
    try {
      await _db.collection('users').doc(uid).update({'isBlocked': isBlocked});
      print('✅ Block status updated');
    } catch (e) {
      print('❌ Error updating block: $e');
      rethrow;
    }
  }

  // ── Update Profile Image ──
  Future<void> updateProfileImage(String uid, String imageUrl) async {
    try {
      await _db.collection('users').doc(uid).update({'profileImage': imageUrl});
      print('✅ Profile image updated');
    } catch (e) {
      print('❌ Error updating image: $e');
      rethrow;
    }
  }

  // ── Delete User ──
  Future<void> deleteUser(String uid) async {
    try {
      await _db.collection('users').doc(uid).delete();
      print('✅ User deleted');
    } catch (e) {
      print('❌ Error deleting user: $e');
      rethrow;
    }
  }

  // ── Save Video to History (users/{userId}/history/{id}) ──
  Future<void> saveVideoToHistory(HistoryVideoModel video) async {
    try {
      await _db
          .collection('users')
          .doc(video.userId)
          .collection('history')
          .doc(video.id)
          .set(video.toMap());
      print('✅ Video saved to history');
    } catch (e) {
      print('❌ Error saving video: $e');
      rethrow;
    }
  }

  // ── Get Video History (user's videos from users/{userId}/history) ──
  Future<List<HistoryVideoModel>> getVideoHistory(String userId) async {
    try {
      final snap = await _db
          .collection('users')
          .doc(userId)
          .collection('history')
          .limit(100)
          .get();
      final list = snap.docs
          .map((d) => HistoryVideoModel.fromMap({...d.data(), 'id': d.id}))
          .toList();
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    } catch (e) {
      print('❌ Error loading history: $e');
      return [];
    }
  }

  // ── Stream Video History ──
  Stream<List<HistoryVideoModel>> streamVideoHistory(String userId) {
    return _db
        .collection('users')
        .doc(userId)
        .collection('history')
        .limit(100)
        .snapshots()
        .map((snap) {
          final list = snap.docs
              .map((d) => HistoryVideoModel.fromMap({...d.data(), 'id': d.id}))
              .toList();
          list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
          return list;
        });
  }

  // ── Drafts (users/{userId}/drafts/{id}) ──
  Future<void> saveDraft(Map<String, dynamic> draftMap) async {
    try {
      final userId = draftMap['userId'] as String? ?? '';
      final id = draftMap['id'] as String? ?? '';
      if (userId.isEmpty || id.isEmpty) return;
      await _db
          .collection('users')
          .doc(userId)
          .collection('drafts')
          .doc(id)
          .set(draftMap);
    } catch (e) {
      print('❌ Error saving draft: $e');
      rethrow;
    }
  }

  Future<List<Map<String, dynamic>>> getDrafts(String userId) async {
    try {
      final snap = await _db
          .collection('users')
          .doc(userId)
          .collection('drafts')
          .limit(100)
          .get();
      final list = snap.docs
          .map((d) => <String, dynamic>{...d.data(), 'id': d.id})
          .toList();
      list.sort((a, b) {
        final aAt = (a['updatedAt'] as num?)?.toInt() ?? 0;
        final bAt = (b['updatedAt'] as num?)?.toInt() ?? 0;
        return bAt.compareTo(aAt);
      });
      return list;
    } catch (e) {
      print('❌ Error loading drafts: $e');
      return [];
    }
  }

  Future<void> deleteDraft(String userId, String id) async {
    try {
      await _db
          .collection('users')
          .doc(userId)
          .collection('drafts')
          .doc(id)
          .delete();
    } catch (e) {
      print('❌ Error deleting draft: $e');
      rethrow;
    }
  }

  // ── Delete Video from History ──
  Future<void> deleteVideoFromHistory(String userId, String id) async {
    try {
      await _db
          .collection('users')
          .doc(userId)
          .collection('history')
          .doc(id)
          .delete();
    } catch (e) {
      print('❌ Error deleting video: $e');
      rethrow;
    }
  }

  // ── Publish History: users/{userId}/publish_history/{id} (SCORM publish records) ──
  Future<void> savePublishHistory(PublishHistoryModel item) async {
    try {
      await _db
          .collection('users')
          .doc(item.userId)
          .collection('publish_history')
          .doc(item.id)
          .set(item.toMap());
    } catch (e) {
      print('❌ Error saving publish: $e');
      rethrow;
    }
  }

  Future<List<PublishHistoryModel>> getPublishHistory(String userId) async {
    try {
      final snap = await _db
          .collection('users')
          .doc(userId)
          .collection('publish_history')
          .orderBy('createdAt', descending: true)
          .limit(50)
          .get();
      return snap.docs
          .map((d) => PublishHistoryModel.fromMap({...d.data(), 'id': d.id}))
          .toList();
    } catch (e) {
      print('❌ Error loading publish history: $e');
      return [];
    }
  }

  /// Admin: all publish history via collectionGroup('publish_history').
  Future<List<PublishHistoryModel>> getAllPublishHistory({int limit = 200}) async {
    try {
      final snap = await _db
          .collectionGroup('publish_history')
          .orderBy('createdAt', descending: true)
          .limit(limit)
          .get();
      return snap.docs
          .map((d) => PublishHistoryModel.fromMap({...d.data(), 'id': d.id}))
          .toList();
    } catch (e) {
      return [];
    }
  }

  // ── Stream User (Real-time) ──
  Stream<UserModel?> streamUser(String uid) {
    return _db.collection('users').doc(uid).snapshots().map((doc) {
      if (doc.exists) {
        return UserModel.fromMap(doc.data() as Map<String, dynamic>);
      }
      return null;
    });
  }
}
