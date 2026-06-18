import 'package:flutter/material.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../services/snackbar_service.dart';

class NetworkUtils {
  static Future<bool> hasInternet() async {
    final connectivityResult = await Connectivity().checkConnectivity();
    return connectivityResult != ConnectivityResult.none;
  }
  
  static Stream<ConnectivityResult> get connectivityStream =>
      Connectivity().onConnectivityChanged;
  
  static Future<bool> checkAndShowMessage(BuildContext context) async {
    final hasInternet = await NetworkUtils.hasInternet();
    if (!hasInternet) {
      SnackbarService.showError(context, 'Pas de connexion internet');
      return false;
    }
    return true;
  }
  
  static Future<void> listenToConnectivity({
    required BuildContext context,
    required VoidCallback onConnected,
    VoidCallback? onDisconnected,
  }) async {
    connectivityStream.listen((ConnectivityResult result) {
      if (result != ConnectivityResult.none) {
        onConnected();
      } else {
        if (onDisconnected != null) {
          onDisconnected();
        } else {
          SnackbarService.showError(context, 'Connexion internet perdue');
        }
      }
    });
  }
}