import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'user_model.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get current user
  User? get currentUser => _auth.currentUser;

  // Auth state changes stream
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Get current user data from Firestore
  Future<UserModel?> getCurrentUserData() async {
    try {
      final user = currentUser;
      if (user == null) return null;

      final doc = await _firestore.collection('users').doc(user.uid).get();
      if (doc.exists) {
        return UserModel.fromMap(doc.data()!);
      }
      return null;
    } catch (e) {
      debugPrint('Error getting current user data: $e');
      return null;
    }
  }

  // Register with email and password
  Future<UserModel?> registerWithEmailAndPassword({
    required String email,
    required String password,
    required String username,
    required String phoneNumber,
    required String city,
  }) async {
    try {
      // Create user with Firebase Auth
      final UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final User? user = result.user;
      if (user == null) return null;

      // Create user document in Firestore
      final UserModel userModel = UserModel(
        uid: user.uid,
        email: email,
        username: username,
        phoneNumber: phoneNumber,
        city: city,
        createdAt: DateTime.now(),
      );

      await _firestore.collection('users').doc(user.uid).set(userModel.toMap());

      return userModel;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      throw 'حدث خطأ غير متوقع: $e';
    }
  }

  // Sign in with email and password
  Future<UserModel?> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      final UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final User? user = result.user;
      if (user == null) return null;

      // Get user data from Firestore
      return await getCurrentUserData();
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      throw 'حدث خطأ غير متوقع: $e';
    }
  }

  // Sign out
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } catch (e) {
      throw 'حدث خطأ أثناء تسجيل الخروج: $e';
    }
  }

  // Reset password
  Future<void> resetPassword({required String email}) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      throw 'حدث خطأ أثناء إرسال رابط استعادة كلمة المرور: $e';
    }
  }

  // Update user profile
  Future<UserModel?> updateUserProfile({
    required String uid,
    String? username,
    String? phoneNumber,
    String? city,
    String? profileImageUrl,
  }) async {
    try {
      final Map<String, dynamic> updateData = {};

      if (username != null) updateData['username'] = username;
      if (phoneNumber != null) updateData['phoneNumber'] = phoneNumber;
      if (city != null) updateData['city'] = city;
      if (profileImageUrl != null) {
        updateData['profileImageUrl'] = profileImageUrl;
      }

      if (updateData.isNotEmpty) {
        await _firestore.collection('users').doc(uid).update(updateData);
      }

      return await getCurrentUserData();
    } catch (e) {
      throw 'حدث خطأ أثناء تحديث الملف الشخصي: $e';
    }
  }

  // Update user ratings
  Future<void> updateUserRating({
    required String uid,
    required double newRating,
    required bool isSeller,
  }) async {
    try {
      final userDoc = _firestore.collection('users').doc(uid);
      final userData = await userDoc.get();

      if (userData.exists) {
        final data = userData.data()!;
        final String ratingField = isSeller ? 'sellerRating' : 'buyerRating';
        final double currentRating = (data[ratingField] ?? 0.0).toDouble();

        // Simple average calculation (in real app, you'd want to track number of ratings)
        final double updatedRating = (currentRating + newRating) / 2;

        await userDoc.update({ratingField: updatedRating});
      }
    } catch (e) {
      throw 'حدث خطأ أثناء تحديث التقييم: $e';
    }
  }

  // Increment successful sales count
  Future<void> incrementSuccessfulSales({required String uid}) async {
    try {
      await _firestore.collection('users').doc(uid).update({
        'successfulSalesCount': FieldValue.increment(1),
      });

      // Check if user should be upgraded to next level
      await _checkAndUpgradeAccountLevel(uid);
    } catch (e) {
      throw 'حدث خطأ أثناء تحديث عدد المبيعات: $e';
    }
  }

  // Check and upgrade account level based on successful sales
  Future<void> _checkAndUpgradeAccountLevel(String uid) async {
    try {
      final userData = await getCurrentUserData();
      if (userData == null) return;

      String newLevel = userData.accountLevel;

      if (userData.successfulSalesCount >= 50 && userData.sellerRating >= 4.5) {
        newLevel = 'ذهبي';
      } else if (userData.successfulSalesCount >= 20 &&
          userData.sellerRating >= 4.0) {
        newLevel = 'مميز';
      }

      if (newLevel != userData.accountLevel) {
        await _firestore.collection('users').doc(uid).update({
          'accountLevel': newLevel,
        });
      }
    } catch (e) {
      debugPrint('Error checking account level: $e');
    }
  }

  // Handle Firebase Auth exceptions
  String _handleAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'weak-password':
        return 'كلمة المرور ضعيفة جداً';
      case 'email-already-in-use':
        return 'البريد الإلكتروني مستخدم بالفعل';
      case 'invalid-email':
        return 'البريد الإلكتروني غير صحيح';
      case 'user-not-found':
        return 'المستخدم غير موجود';
      case 'wrong-password':
        return 'كلمة المرور غير صحيحة';
      case 'user-disabled':
        return 'تم تعطيل هذا الحساب';
      case 'too-many-requests':
        return 'تم تجاوز عدد المحاولات المسموح، يرجى المحاولة لاحقاً';
      case 'operation-not-allowed':
        return 'هذه العملية غير مسموحة';
      case 'invalid-credential':
        return 'بيانات الاعتماد غير صحيحة';
      default:
        return 'حدث خطأ في المصادقة: ${e.message}';
    }
  }

  // Check if email is verified
  bool get isEmailVerified => currentUser?.emailVerified ?? false;

  // Send email verification
  Future<void> sendEmailVerification() async {
    try {
      await currentUser?.sendEmailVerification();
    } catch (e) {
      throw 'حدث خطأ أثناء إرسال رابط التحقق: $e';
    }
  }

  // Delete user account
  Future<void> deleteAccount() async {
    try {
      final user = currentUser;
      if (user == null) return;

      // Delete user data from Firestore
      await _firestore.collection('users').doc(user.uid).delete();

      // Delete user from Firebase Auth
      await user.delete();
    } catch (e) {
      throw 'حدث خطأ أثناء حذف الحساب: $e';
    }
  }
}
