import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/app_provider.dart';
import 'screens/picture_library_screen.dart';

void main() {
  runApp(const PictureStudyApp());
}

class PictureStudyApp extends StatelessWidget {
  const PictureStudyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AppProvider(),
      child: MaterialApp(
        title: 'PictureStudy',
        theme: ThemeData(
          primarySwatch: Colors.blue,
          useMaterial3: true,
        ),
        home: const PictureLibraryScreen(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
