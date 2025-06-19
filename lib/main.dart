import 'package:employement_management_app/services/chat_service.dart' show ChatService;
import 'package:employement_management_app/services/hire_request_services.dart' show HireRequestService;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import './pages/navigator.dart';
import './pages/auth_service.dart';
import 'package:firebase_core/firebase_core.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  if (kIsWeb) {
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: "AIzaSyAT5ZIGMMAVo8Ts2689XrEbVJME4FphI8I",
        authDomain: "employee-management-app-a6795.firebaseapp.com",
        projectId: "employee-management-app-a6795",
        storageBucket: "employee-management-app-a6795.firebasestorage.app",
        messagingSenderId: "622872515099",
        appId: "1:622872515099:web:3d607e7577689be3779ebe",
      ),
    );
  } else {
    await Firebase.initializeApp();
  }
  
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider(create: (_) => AuthService()), // Changed from ChangeNotifierProvider
        Provider<HireRequestService>(create: (_) => HireRequestService()),
        Provider<ChatService>(create: (_) => ChatService()),
        // Add other providers here if needed
      ],
      child: MaterialApp(
        title: 'Domestic Worker Platform',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.light(
            primary: Colors.blue.shade700,
            secondary: Colors.blue.shade500,
            surface: Colors.white,
            background: Colors.white,
            onPrimary: Colors.white,
            onSurface: Colors.black87,
          ),
          inputDecorationTheme: InputDecorationTheme(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.blue.shade200),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.blue.shade200),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.blue.shade700, width: 2),
            ),
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue.shade700,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
          textButtonTheme: TextButtonThemeData(
            style: TextButton.styleFrom(
              foregroundColor: Colors.blue.shade700,
            ),
          ),
        ),
        home: AuthWrapper(),
      ),
    );
  }
}