import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../models/app_user.dart';
import 'parcel_repository.dart';

/// Firebase-д хуулбар хадгалах.
///
/// Апп өгөгдлөө SQLite-аас уншина. Өөрчлөлт бүрийн дараа тухайн ачааг
/// Firestore руу бас бичнэ. Firestore-д хэн юу хийж болохыг
/// firestore.rules (Security Rules) шалгана. Тийм учраас Firebase Auth-аар
/// нэвтэрсэн байх хэрэгтэй.
///
/// Интернэтгүй үед алдаа гарвал апп зогсохгүй, зөвхөн log-д бичнэ.
class CloudSync {
  CloudSync(this._parcelRepo);

  final ParcelRepository _parcelRepo;

  FirebaseAuth get _auth => FirebaseAuth.instance;
  FirebaseFirestore get _firestore => FirebaseFirestore.instance;

  /// Firebase Auth email шаарддаг тул утсыг email болгоно.
  /// 99112233 -> 99112233@cargo.app
  static String emailFor(String phone) => '$phone@cargo.app';

  /// Firebase-д нэвтэрнэ. Бүртгэлгүй бол үүсгэнэ.
  /// Дараа нь users/{uid} баримтад нэр, утас, ролийг бичнэ.
  Future<void> signIn(AppUser user, String password) async {
    try {
      final email = emailFor(user.phone);
      UserCredential credential;
      try {
        credential = await _auth
            .signInWithEmailAndPassword(email: email, password: password)
            .timeout(const Duration(seconds: 10));
      } on FirebaseAuthException catch (e) {
        if (e.code != 'user-not-found' && e.code != 'invalid-credential') {
          rethrow;
        }
        // Firebase-д анх удаа нэвтэрч байна, бүртгэл үүсгэнэ.
        credential = await _auth
            .createUserWithEmailAndPassword(email: email, password: password)
            .timeout(const Duration(seconds: 10));
      }

      final uid = credential.user!.uid;
      unawaited(
        _firestore
            .collection('users')
            .doc(uid)
            .set({
              'name': user.name,
              'phone': user.phone,
              'role': user.role.name,
            })
            .catchError(_logError),
      );
    } catch (e) {
      _logError(e);
    }
  }

  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } catch (e) {
      _logError(e);
    }
  }

  /// Ачааг SQLite-аас уншаад Firestore-д бичнэ.
  /// isOwner: хэрэглэгч өөрөө бичиж байгаа бол true (ownerUid-г тавина),
  /// админ бичиж байгаа бол false (эзнийг өөрчлөхгүй).
  Future<void> saveParcel(int parcelId, {required bool isOwner}) async {
    try {
      final uid = _auth.currentUser?.uid;
      if (uid == null) {
        debugPrint('Firebase-д нэвтрээгүй тул хуулсангүй');
        return;
      }
      final parcel = await _parcelRepo.getParcel(parcelId);
      if (parcel == null) return;
      final history = await _parcelRepo.getHistory(parcelId);

      final data = <String, dynamic>{
        'trackCode': parcel.trackCode,
        'description': parcel.description,
        'status': parcel.status.name,
        'weightKg': parcel.weightKg,
        'price': parcel.price,
        'createdAt': parcel.createdAt.toIso8601String(),
        'ownerName': parcel.ownerName,
        'ownerPhone': parcel.ownerPhone,
        // Төлөвийн түүхийг ачаатай нэг баримтад хадгална.
        'history': [
          for (final h in history)
            {
              'status': h.status.name,
              'changedAt': h.changedAt.toIso8601String(),
            },
        ],
      };
      if (isOwner) {
        data['ownerUid'] = uid;
      }

      // await хийхгүй: интернэтгүй үед Firestore өөрөө дараалалд хийгээд
      // холбогдох үед илгээнэ.
      unawaited(
        _firestore
            .collection('parcels')
            .doc(parcelId.toString())
            .set(data, SetOptions(merge: true))
            .catchError(_logError),
      );
    } catch (e) {
      _logError(e);
    }
  }

  Future<void> deleteParcel(int parcelId) async {
    try {
      unawaited(
        _firestore
            .collection('parcels')
            .doc(parcelId.toString())
            .delete()
            .catchError(_logError),
      );
    } catch (e) {
      _logError(e);
    }
  }

  void _logError(Object error) {
    debugPrint('Firebase алдаа: $error');
  }
}
