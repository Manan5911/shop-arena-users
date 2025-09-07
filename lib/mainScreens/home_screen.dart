import 'dart:developer';

import 'package:carousel_slider/carousel_slider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:provider/provider.dart';
import 'package:shop_arena_users/functions/functions.dart';
import 'package:shop_arena_users/global/global.dart';
import 'package:shop_arena_users/push_notifications/push_notification_system.dart';
import 'package:shop_arena_users/splashScreen/splash_screen.dart';
import 'package:shop_arena_users/widgets/sellers_ui_design_widget.dart';
import '../consts/app_colors.dart';
import '../models/sellers.dart';
import '../providers/theme_provider.dart';
import '../widgets/subtitle_text.dart';
import '../widgets/text_delegate_header.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {

  restrictBlockedUsersFromUsingUsersApp() async{
    await FirebaseFirestore.instance.collection("users").doc(sharedPreferences!.getString("uid")).get().then((snapshot){
      if(snapshot.data()!["status"] != "approved"){
        showReusableSnackBar(context, "You are blocked by admin!");
        showReusableSnackBar(context, "Contact admin: admin@gmail.com");

        FirebaseAuth.instance.signOut();
        Navigator.push(context, MaterialPageRoute(builder: (c) => SplashScreen()));
      }
      else {
        cartMethods.clearCart(context);
      }
    });
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    PushNotificationSystem pushNotificationSystem = PushNotificationSystem();
    pushNotificationSystem.whenNotificationReceived();
    pushNotificationSystem.generateDeviceRecognitionToken();
    restrictBlockedUsersFromUsingUsersApp();
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(6.0),
              child: SizedBox(
                height: MediaQuery.of(context).size.height * 0.3,
                width: MediaQuery.of(context).size.width,
                child: CarouselSlider(
                  options: CarouselOptions(
                    height: MediaQuery.of(context).size.height * 0.9,
                    aspectRatio: 16/9,
                    viewportFraction: 0.8,
                    initialPage: 0,
                    enableInfiniteScroll: true,
                    reverse: false,
                    autoPlay: true,
                    autoPlayInterval: const Duration(seconds: 3),
                    autoPlayAnimationDuration: const Duration(milliseconds: 800),
                    autoPlayCurve: Curves.fastOutSlowIn,
                    enlargeCenterPage: true,
                    scrollDirection: Axis.horizontal
                  ),
                  items: itemsImagesList.map((index) {
                    return Builder(builder: (BuildContext c){
                      return Container(
                        width: MediaQuery.of(context).size.width,
                        margin: const EdgeInsets.symmetric(horizontal: 1.0),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(40),
                          child: Image.asset(
                            index,
                            fit: BoxFit.fill,
                          ),
                        ),
                      );
                    });
                  }).toList(),
                ),
              ),
            ),
          ),
          SliverPersistentHeader(
            pinned: true, delegate: TextDelegateHeader(title: "Active Sellers"),),
          StreamBuilder(
            stream: FirebaseFirestore.instance.collection("sellers").snapshots(),
            builder: (context, AsyncSnapshot dataSnapshot){
              if(dataSnapshot.hasData){
                return SliverStaggeredGrid.countBuilder(
                  crossAxisCount: 1,
                  staggeredTileBuilder: (c) => StaggeredTile.fit(1),
                  itemBuilder: (context, index){
                    Sellers model = Sellers.fromJson(
                      dataSnapshot.data.docs[index].data() as Map<String, dynamic>
                    );
                    return SellersUIDesignWidget(model: model);
                  },
                  itemCount: dataSnapshot.data.docs.length,
                );
              } else {
                return const SliverToBoxAdapter(
                  child: Center(
                    child: Text(
                      "No seller data exists!"
                    ),
                  ),
                );
              }
            },
          )
        ],
      )
    );
  }
}
