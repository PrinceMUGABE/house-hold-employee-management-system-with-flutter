import 'dart:developer';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../models/user_role.dart';

class AuthService {
  final _auth = FirebaseAuth.instance;
  final _firestore = FirebaseFirestore.instance;

  // Connection retry configuration
  static const int maxRetries = 3;
  static const Duration retryDelay = Duration(seconds: 2);

  // Convert enum to string for storage
  String _roleToString(UserRole role) {
    switch (role) {
      case UserRole.houseHolder:
        return 'house_holder';
      case UserRole.houseHelper:
        return 'house_helper';

      case UserRole.admin:
        return 'admin';
    }
  }

  // Convert string to enum for retrieval
  UserRole _stringToRole(String roleString) {
    switch (roleString) {
      case 'house_holder':
        return UserRole.houseHolder;
      case 'house_helper':
        return UserRole.houseHelper;

      case 'admin':
        return UserRole.admin;
        
      default:
        log('Invalid role string: $roleString');
        throw Exception('Invalid role string: $roleString');
    }
  }

  // Get current user
  User? get currentUser => _auth.currentUser;

  // Check if user is logged in
  bool get isLoggedIn => _auth.currentUser != null;

  // Retry mechanism for Firestore operations
  Future<T> _retryOperation<T>(
    Future<T> Function() operation, {
    int retries = maxRetries,
  }) async {
    for (int attempt = 1; attempt <= retries; attempt++) {
      try {
        return await operation();
      } catch (e) {
        log("Attempt $attempt failed: $e");
        if (attempt == retries) {
          rethrow;
        }
        await Future.delayed(retryDelay * attempt);
      }
    }
    throw Exception("All retry attempts failed");
  }

  // Enhanced Safe Firestore write operation with better permission error handling
  Future<void> _safeFirestoreWrite(Future<void> Function() operation) async {
    try {
      await _retryOperation(() => operation());
    } on FirebaseException catch (e) {
      log("Firestore error: ${e.code} - ${e.message}");

      // Handle specific permission errors
      if (e.code == 'permission-denied') {
        throw "Permission denied. Please check your account settings or contact support.";
      } else if (e.code == 'unavailable' || e.code == 'deadline-exceeded') {
        throw "Service temporarily unavailable. Please try again.";
      } else if (e.code == 'unauthenticated') {
        throw "Authentication required. Please log in again.";
      } else if (e.code == 'not-found') {
        throw "Database configuration error. Please contact support.";
      }

      throw "Database error: ${e.message}";
    } catch (e) {
      if (e is String) rethrow;
      log("Firestore write error: $e");
      throw "Failed to save data. Please check your connection and try again.";
    }
  }

  Future<User?> createUserWithEmailAndPassword(
    String email,
    String password,
    UserRole role,
  ) async {
    try {
      log(
        "Starting user registration for email: $email with role: ${role.displayName}",
      );

      // Create user with Firebase Auth
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (cred.user != null) {
        log("User created successfully in Firebase Auth: ${cred.user!.uid}");

        // Prepare user data
        final userData = {
          'email': email.toLowerCase().trim(),
          'role': _roleToString(role),
          'createdAt': FieldValue.serverTimestamp(),
          'uid': cred.user!.uid,
          'isEmailVerified': false,
          'lastLoginAt': FieldValue.serverTimestamp(),
        };

        log("Preparing to save user data: $userData");

        // Store user data in Firestore with retry mechanism
        await _safeFirestoreWrite(() async {
          await _firestore
              .collection('users')
              .doc(cred.user!.uid)
              .set(userData);
          log("User data saved successfully to Firestore");
        });

        // Verify the data was saved correctly
        try {
          final savedDoc = await _firestore
              .collection('users')
              .doc(cred.user!.uid)
              .get();
          if (savedDoc.exists) {
            final savedData = savedDoc.data() as Map<String, dynamic>;
            log("Verified saved data: $savedData");
            log("Saved role: ${savedData['role']}");
          } else {
            log("WARNING: Document was not found after saving!");
          }
        } catch (e) {
          log("Error verifying saved data: $e");
        }

        // Send email verification (non-blocking)
        try {
          await cred.user!.sendEmailVerification();
          log("Email verification sent to: $email");
        } catch (e) {
          log("Failed to send email verification: $e");
          // Don't throw error for email verification failure
        }
      }

      return cred.user;
    } on FirebaseAuthException catch (e) {
      log("Registration FirebaseAuth error: ${e.code} - ${e.message}");
      throw _handleFirebaseAuthError(e);
    } catch (e) {
      if (e is String) throw e;
      log("Registration error: $e");
      throw "Something went wrong during registration";
    }
  }


  // Google signin

  // Fixed Google signin method
  Future<UserCredential?> signInWithGoogle() async {
    try {
      // Create GoogleSignIn instance with proper constructor
      final GoogleSignIn googleSignIn = GoogleSignIn(
        scopes: ['email', 'profile'], // Optional: specify scopes
      );
      
      // Begin interactive sign-in process
      final GoogleSignInAccount? gUser = await googleSignIn.signIn();
      
      // If user cancels the sign-in process
      if (gUser == null) {
        log("Google sign-in cancelled by user");
        return null;
      }

      // Obtain auth details from the request
      final GoogleSignInAuthentication gAuth = await gUser.authentication;

      // Create a new credential for the user
      final credential = GoogleAuthProvider.credential(
        accessToken: gAuth.accessToken,
        idToken: gAuth.idToken,
      );

      // Finally, sign in
      final UserCredential userCredential = await _auth.signInWithCredential(credential);
      
      // Check if user data exists in Firestore, if not create it
      if (userCredential.user != null) {
        await _ensureUserDataExists(userCredential.user!, UserRole.houseHolder); // Default role
      }
      
      log("Google sign-in successful for user: ${userCredential.user?.email}");
      return userCredential;
      
    } on FirebaseAuthException catch (e) {
      log("Google sign-in FirebaseAuth error: ${e.code} - ${e.message}");
      throw _handleFirebaseAuthError(e);
    } catch (e) {
      log("Google sign-in error: $e");
      throw "Failed to sign in with Google. Please try again.";
    }
  }
    
  
  // Helper method to ensure user data exists in Firestore
  Future<void> _ensureUserDataExists(User user, UserRole defaultRole) async {
    try {
      final userDoc = await _firestore.collection('users').doc(user.uid).get();
      
      if (!userDoc.exists) {
        // Create user document if it doesn't exist
        final userData = {
          'email': user.email?.toLowerCase().trim() ?? '',
          'role': _roleToString(defaultRole),
          'createdAt': FieldValue.serverTimestamp(),
          'uid': user.uid,
          'isEmailVerified': user.emailVerified,
          'lastLoginAt': FieldValue.serverTimestamp(),
          'displayName': user.displayName ?? '',
          'photoURL': user.photoURL ?? '',
          'provider': 'google',
        };
        
        await _safeFirestoreWrite(() async {
          await _firestore.collection('users').doc(user.uid).set(userData);
          log("User data created for Google sign-in user: ${user.uid}");
        });
      } else {
        // Update last login time for existing user
        await _safeFirestoreWrite(() async {
          await _firestore.collection('users').doc(user.uid).update({
            'lastLoginAt': FieldValue.serverTimestamp(),
          });
          log("Updated login time for existing Google user: ${user.uid}");
        });
      }
    } catch (e) {
      log("Error ensuring user data exists: $e");
      // Don't throw error here as sign-in was successful
    }
  }

  Future<User?> loginUserWithEmailAndPassword(
    String email,
    String password,
  ) async {
    try {
      log("Starting login for email: $email");

      final cred = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (cred.user != null) {
        log("User logged in successfully: ${cred.user!.uid}");

        // Check user data immediately after login
        try {
          final userDoc = await _firestore
              .collection('users')
              .doc(cred.user!.uid)
              .get();
          if (userDoc.exists) {
            final userData = userDoc.data() as Map<String, dynamic>;
            log("User data found after login: $userData");
            log("User role after login: ${userData['role']}");
          } else {
            log("WARNING: No user document found for UID: ${cred.user!.uid}");
          }
        } catch (e) {
          log("Error checking user data after login: $e");
        }

        // Update last login time (non-blocking)
        _safeFirestoreWrite(() async {
          await _firestore.collection('users').doc(cred.user!.uid).update({
            'lastLoginAt': FieldValue.serverTimestamp(),
          });
        }).catchError((e) {
          log("Failed to update login time: $e");
          // Don't block login for this failure
        });
      }

      return cred.user;
    } on FirebaseAuthException catch (e) {
      log("Login FirebaseAuth error: ${e.code} - ${e.message}");
      throw _handleFirebaseAuthError(e);
    } catch (e) {
      log("Login error: $e");
      throw "Something went wrong during login";
    }
  }

  // Enhanced Password Reset Service with better error handling
  Future<void> resetPassword(String email) async {
    try {
      // Validate email format
      if (!_isValidEmail(email)) {
        throw "Please enter a valid email address";
      }

      // Send password reset email
      await _auth.sendPasswordResetEmail(email: email.toLowerCase());

      // Log the password reset request (non-blocking)
      _safeFirestoreWrite(() async {
        await _firestore.collection('password_resets').add({
          'email': email.toLowerCase(),
          'requestedAt': FieldValue.serverTimestamp(),
          'status': 'sent',
        });
      }).catchError((e) {
        log("Failed to log password reset: $e");
        // Don't block password reset for logging failure
      });

      log("Password reset email sent to: $email");
    } on FirebaseAuthException catch (e) {
      log("Password reset FirebaseAuth error: ${e.code} - ${e.message}");
      throw _handleFirebaseAuthError(e);
    } catch (e) {
      if (e is String) throw e;
      log("Password reset error: $e");
      throw "Failed to send password reset email. Please try again.";
    }
  }

  // Confirm password reset with code
  Future<void> confirmPasswordReset(String code, String newPassword) async {
    try {
      if (newPassword.length < 6) {
        throw "Password must be at least 6 characters long";
      }

      await _auth.confirmPasswordReset(code: code, newPassword: newPassword);
      log("Password successfully reset");
    } on FirebaseAuthException catch (e) {
      log("Password reset confirmation error: ${e.code} - ${e.message}");
      throw _handleFirebaseAuthError(e);
    } catch (e) {
      log("Password reset confirmation error: $e");
      throw "Failed to reset password. Please try again.";
    }
  }

  // Verify password reset code
  Future<String> verifyPasswordResetCode(String code) async {
    try {
      final email = await _auth.verifyPasswordResetCode(code);
      return email;
    } on FirebaseAuthException catch (e) {
      log("Password reset code verification error: ${e.code} - ${e.message}");
      throw _handleFirebaseAuthError(e);
    } catch (e) {
      log("Password reset code verification error: $e");
      throw "Invalid or expired reset code";
    }
  }

  // Change password for logged in user
  Future<void> changePassword(
    String currentPassword,
    String newPassword,
  ) async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        throw "No user is currently logged in";
      }

      if (newPassword.length < 6) {
        throw "New password must be at least 6 characters long";
      }

      // Re-authenticate user with current password
      final credential = EmailAuthProvider.credential(
        email: user.email!,
        password: currentPassword,
      );

      await user.reauthenticateWithCredential(credential);

      // Update password
      await user.updatePassword(newPassword);

      // Log password change (non-blocking)
      _safeFirestoreWrite(() async {
        await _firestore.collection('users').doc(user.uid).update({
          'passwordChangedAt': FieldValue.serverTimestamp(),
        });
      }).catchError((e) {
        log("Failed to log password change: $e");
      });

      log("Password successfully changed for user: ${user.email}");
    } on FirebaseAuthException catch (e) {
      log("Change password error: ${e.code} - ${e.message}");
      throw _handleFirebaseAuthError(e);
    } catch (e) {
      log("Change password error: $e");
      throw "Failed to change password. Please try again.";
    }
  }

  Future<void> signout() async {
    try {
      final user = _auth.currentUser;

      // Attempt Firestore update but don't let it block signout
      if (user != null) {
        try {
          await _firestore.collection('users').doc(user.uid).update({
            'lastLogoutAt': FieldValue.serverTimestamp(),
          });
        } catch (e) {
          log("Failed to update logout time (non-critical): $e");
        }
      }

      await _auth.signOut();
      log("User signed out successfully");
    } catch (e) {
      log("Signout error: $e");
      throw "Failed to sign out. Please try again.";
    }
  }

  // Enhanced role retrieval with better mobile support
  Future<UserRole?> getCurrentUserRole() async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        log("No current user found");
        return null;
      }

      log("Getting role for user: ${user.uid}");

      return await _retryOperation(() async {
        // Use server and cache for better mobile performance
        final doc = await _firestore
            .collection('users')
            .doc(user.uid)
            .get(const GetOptions(source: Source.serverAndCache));

        if (doc.exists) {
          final data = doc.data() as Map<String, dynamic>;
          log("Retrieved user data: $data");

          final roleString = data['role'] as String?;
          log("Role string from Firestore: $roleString");

          if (roleString != null && roleString.isNotEmpty) {
            UserRole role;
            try {
              role = _stringToRole(roleString);
            } catch (e) {
              log("Error converting role string: $e");
              return null;
            }
            log("Converted role: ${role.displayName}");
            return role;
          } else {
            log("No role found in user data or role is empty");
          }
        } else {
          log("User document does not exist for UID: ${user.uid}");
        }
        return null;
      });
    } catch (e) {
      log("Error getting user role: $e");
      return null;
    }
  }

  // Get user data including role with offline fallback
  Future<Map<String, dynamic>?> getCurrentUserData() async {
    try {
      final user = _auth.currentUser;
      if (user == null) return null;

      return await _retryOperation(() async {
        final doc = await _firestore.collection('users').doc(user.uid).get();
        if (doc.exists) {
          final data = doc.data() as Map<String, dynamic>;
          log("Retrieved complete user data: $data");
          return data;
        }
        return null;
      });
    } catch (e) {
      log("Error getting user data: $e");
      return null;
    }
  }

  // Update user role
  Future<void> updateUserRole(UserRole role) async {
    final user = _auth.currentUser;
    if (user == null) throw "No user is currently logged in";

    await _safeFirestoreWrite(() async {
      await _firestore.collection('users').doc(user.uid).update({
        'role': _roleToString(role),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }

  // Enhanced profile completion check with better error handling
  Future<bool> isHouseHelperProfileComplete() async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        log("No current user found for profile check");
        return false;
      }

      log("Checking profile completion for user: ${user.uid}");

      // Use retry mechanism for mobile network issues
      return await _retryOperation(() async {
        final doc = await _firestore
            .collection('house_helpers')
            .doc(user.uid)
            .get(
              const GetOptions(source: Source.serverAndCache),
            ); // Allow cache fallback

        if (doc.exists) {
          final data = doc.data() as Map<String, dynamic>;
          log("Profile data retrieved: $data");

          // Check required fields with null safety
          final requiredFields = [
            'fullName',
            'phoneNumber',
            'dateOfBirth',
            'address',
          ];

          final isComplete = requiredFields.every((field) {
            final value = data[field];
            final hasValue =
                value != null && value.toString().trim().isNotEmpty;
            if (!hasValue) {
              log("Missing or empty field: $field");
            }
            return hasValue;
          });

          final profileCompleteFlag = data['isProfileComplete'] ?? false;
          final finalResult = isComplete && profileCompleteFlag;

          log("Profile completion check result: $finalResult");
          log("Required fields complete: $isComplete");
          log("Profile complete flag: $profileCompleteFlag");

          return finalResult;
        } else {
          log(
            "House helper profile document does not exist for user: ${user.uid}",
          );
          return false;
        }
      });
    } catch (e) {
      log("Error checking profile completion: $e");
      // On error, assume profile is incomplete to be safe
      return false;
    }
  }

  // Mark house helper profile as complete
  Future<void> markHouseHelperProfileComplete() async {
    final user = _auth.currentUser;
    if (user == null) throw "No user is currently logged in";

    await _safeFirestoreWrite(() async {
      await _firestore.collection('house_helpers').doc(user.uid).update({
        'isProfileComplete': true,
        'profileCompletedAt': FieldValue.serverTimestamp(),
      });
    });
  }

  // Send email verification
  Future<void> sendEmailVerification() async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        throw "No user is currently logged in";
      }

      if (user.emailVerified) {
        throw "Email is already verified";
      }

      await user.sendEmailVerification();
      log("Email verification sent to: ${user.email}");
    } on FirebaseAuthException catch (e) {
      log("Send email verification error: ${e.code} - ${e.message}");
      throw _handleFirebaseAuthError(e);
    } catch (e) {
      log("Send email verification error: $e");
      throw "Failed to send verification email";
    }
  }

  // Check email verification status
  Future<bool> checkEmailVerification() async {
    try {
      final user = _auth.currentUser;
      if (user == null) return false;

      await user.reload();
      final updatedUser = _auth.currentUser;

      if (updatedUser?.emailVerified == true) {
        // Update verification status in Firestore (non-blocking)
        _safeFirestoreWrite(() async {
          await _firestore.collection('users').doc(updatedUser!.uid).update({
            'isEmailVerified': true,
            'emailVerifiedAt': FieldValue.serverTimestamp(),
          });
        }).catchError((e) {
          log("Failed to update email verification status: $e");
        });
        return true;
      }

      return false;
    } catch (e) {
      log("Check email verification error: $e");
      return false;
    }
  }

  // Get current user stream
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Get user data stream with error handling
  Stream<Map<String, dynamic>?> getCurrentUserDataStream() {
    final user = _auth.currentUser;
    if (user != null) {
      return _firestore
          .collection('users')
          .doc(user.uid)
          .snapshots()
          .map((doc) => doc.exists ? doc.data() : null)
          .handleError((error) {
            log("User data stream error: $error");
            return null;
          });
    }
    return Stream.value(null);
  }

  // Utility method to validate email
  bool _isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }

  // Handle Firebase Auth errors with user-friendly messages
  String _handleFirebaseAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'weak-password':
        return 'The password provided is too weak.';
      case 'email-already-in-use':
        return 'An account already exists for that email.';
      case 'invalid-email':
        return 'The email address is not valid.';
      case 'user-disabled':
        return 'This user account has been disabled.';
      case 'user-not-found':
        return 'No user found for that email.';
      case 'wrong-password':
        return 'Wrong password provided for that user.';
      case 'invalid-credential':
        return 'The provided credentials are invalid.';
      case 'too-many-requests':
        return 'Too many requests. Please try again later.';
      case 'operation-not-allowed':
        return 'This operation is not allowed.';
      case 'requires-recent-login':
        return 'Please log in again to perform this action.';
      case 'expired-action-code':
        return 'The action code has expired.';
      case 'invalid-action-code':
        return 'The action code is invalid.';
      case 'network-request-failed':
        return 'Network error. Please check your connection.';
      default:
        return e.message ?? 'An unknown error occurred.';
    }
  }
}
