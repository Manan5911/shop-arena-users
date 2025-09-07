import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shop_arena_users/assistantMethods/address_changer.dart';
import 'package:shop_arena_users/global/global.dart';
import 'package:shop_arena_users/mainScreens/save_new_address.dart';
import 'package:shop_arena_users/models/address.dart';
import 'package:shop_arena_users/widgets/address_design_widget.dart';

import '../widgets/app_name_text.dart';

class AddressScreen extends StatefulWidget {

  String? sellerUID;
  double? totalAmount;

  AddressScreen({this.sellerUID, this.totalAmount});

  @override
  State<AddressScreen> createState() => _AddressScreenState();
}

class _AddressScreenState extends State<AddressScreen> {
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
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(context, MaterialPageRoute(builder: (c) =>
              SaveNewAddressScreen(
                  sellerUID: widget.sellerUID.toString(),
                  totalAmount: widget.totalAmount!.toDouble()
              )));
        },
        label: const Text("Add New Address"),
        icon: const Icon(
          Icons.add_location,
          color: Colors.white,
        ),
      ),
      body: Column(
        children: [
          Consumer<AddressChanger>(builder: (context, address, c) {
            return Flexible(child: StreamBuilder(
              stream: FirebaseFirestore.instance.collection("users").doc(sharedPreferences!.getString("uid")).collection("userAddress").snapshots(),
              builder: (context, AsyncSnapshot dataSnapshot){
                if(dataSnapshot.hasData){
                  if(dataSnapshot.data.docs.length > 0){
                    return ListView.builder(
                        itemBuilder: (context, index){
                          return AddressDesignWidget(
                           addressModel: Address.fromJson(
                             dataSnapshot.data.docs[index].data() as Map<String, dynamic>
                           ),
                            index: address.count,
                            value: index,
                            addressID: dataSnapshot.data.docs[index].id,
                            totalAmount: widget.totalAmount,
                            sellerUID: widget.sellerUID,
                          );
                        },
                      itemCount: dataSnapshot.data.docs.length,
                    );
                  }
                  else {
                    return Container();
                  }
                }
                else {
                  return const Center(
                    child: Text("No data exists"),
                  );
                }
              },
            ));
          })
        ],
      ),
    );
  }
}
