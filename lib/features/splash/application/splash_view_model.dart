import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final splashViewModelProvider = ChangeNotifierProvider<SplashViewModel>((ref) {
  return SplashViewModel();
});

class SplashViewModel extends ChangeNotifier {
  void onGetStarted(BuildContext context) {
    // Navigate to next page or init services
    Navigator.pushReplacementNamed(context, '/home');
  }
}