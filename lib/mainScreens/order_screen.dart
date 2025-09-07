import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:shop_arena_users/global/global.dart';
import 'package:shop_arena_users/mainScreens/order_card.dart';

import '../widgets/app_name_text.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({Key? key}) : super(key: key);

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Image.asset("assets/images/bag/shopping_cart.png"),
        ),
        title: const AppNameTextWidget(),
        automaticallyImplyLeading: true,
      ),
      body: StreamBuilder(
        stream: FirebaseFirestore.instance.collection("users").doc(sharedPreferences!.getString("uid")).collection("orders").where("status", isEqualTo: "normal").orderBy("orderTime", descending: true).snapshots(),
        builder: (c, AsyncSnapshot dataSnapshot){
          if(dataSnapshot.hasData){
            return ListView.builder(
              itemCount: dataSnapshot.data.docs.length,
              itemBuilder: (c, index){
                return FutureBuilder(
                  future: FirebaseFirestore.instance.collection("items").where("itemID", whereIn: cartMethods.seperateOrderItemIDs((dataSnapshot.data.docs[index].data() as Map<String, dynamic>)["productIDs"]))
                      .where("orderBy", whereIn: (dataSnapshot.data.docs[index].data() as Map<String, dynamic>)["uid"])
                       .orderBy("publishedDate", descending: true)
                      .get(),
                  builder: (c, AsyncSnapshot snapshot){
                    if(snapshot.hasData){
                      return OrderCard(
                        itemCount: snapshot.data.docs.length,
                        data: snapshot.data.docs,
                        orderId: dataSnapshot.data.docs[index].id,
                        seperateQuantitiesList: cartMethods.seperateOrderItemQuantities((dataSnapshot.data.docs[index].data() as Map<String, dynamic>)["productIDs"]),
                      );
                    }
                    else {
                      return Center(
                        child: Text(
                            "No data exists"
                        ),
                      );
                    }
                  },
                );
              },
            );
          }
          else {
            return Center(
              child: Text(
                "No data exists"
              ),
            );
          }
        },
      ),
    );
  }
}
