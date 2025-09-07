import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:shop_arena_users/global/global.dart';

class PushNotificationSystem{
  FirebaseMessaging messaging = FirebaseMessaging.instance;

  Future whenNotificationReceived() async {
    FirebaseMessaging.instance.getInitialMessage().then((RemoteMessage? remoteMessage){
      if(remoteMessage != null){

      }
    });
    FirebaseMessaging.onMessage.listen((RemoteMessage? remoteMessage){
      if(remoteMessage != null){

      }
    });
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage? remoteMessage){
      if(remoteMessage != null){

      }
    });
  }

  Future generateDeviceRecognitionToken() async {
    String? registrationDeviceToken = await messaging.getToken();
    FirebaseFirestore.instance.collection("users").doc(sharedPreferences!.getString("uid")).update({
      "userDeviceToken": registrationDeviceToken
    });

    messaging.subscribeToTopic("allSellers");
    messaging.subscribeToTopic("allUsers");
  }
}