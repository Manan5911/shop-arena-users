import 'package:cart_stepper/cart_stepper.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shimmer/shimmer.dart';
import 'package:shop_arena_users/assistantMethods/cart_methods.dart';
import 'package:shop_arena_users/mainScreens/virtual_ar_view_screen.dart';
import 'package:shop_arena_users/widgets/appbar_cart_badge.dart';
import '../global/global.dart';
import '../models/items.dart';
import '../widgets/title_text.dart';

class ItemsDetailsScreen extends StatefulWidget {
  Items? model;

  ItemsDetailsScreen({this.model});

  @override
  State<ItemsDetailsScreen> createState() => _ItemsDetailsScreenState();
}

class _ItemsDetailsScreenState extends State<ItemsDetailsScreen> {

  int counterLimit = 1;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBarCartBadge(sellerUID: widget.model!.sellerUID.toString()),
      floatingActionButton: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          const SizedBox(
            height: 10,
          ),
          FloatingActionButton.extended(
              onPressed: () {
                Navigator.push(context, MaterialPageRoute(builder: (c) => VirtualARViewScreen(
                  clickedItemImageLink: widget.model!.thumbnailUrl.toString()
                )));
              },
            label: const Text("Try AR view"),
            heroTag: "btn2",
            icon: const Icon(
              Icons.camera,
              color: Colors.white,
            ),
            backgroundColor: Colors.red,
          ),
          FloatingActionButton.extended(
            onPressed: () {
              int itemCounter = counterLimit;
              //  check if item already exists in cart
              // add item to cart
              List<String> itemIDsList = cartMethods.seperateItemIDsFromUserCartList();
              if(itemIDsList.contains(widget.model!.itemID)){
                Fluttertoast.showToast(msg: "Item is already in cart.");
              }
              else {
                cartMethods.addItemToCart(
                    widget.model!.itemID.toString(),
                    itemCounter,
                    context
                );
              }
            },
            label: const Text("Add To Cart"),
            heroTag: "btn2",
            icon: const Icon(
              Icons.add_shopping_cart_rounded,
              color: Colors.white,
            ),
            backgroundColor: Colors.red,
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
                height: 400,
                width: double.infinity,
                child: Image.network(widget.model!.thumbnailUrl.toString())),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Center(
                child: CartStepperInt(
                  count: counterLimit,
                  size: 50,
                  style: CartStepperStyle(
                    activeBackgroundColor: Colors.red,
                    activeForegroundColor: Colors.white,
                    backgroundColor: Colors.pinkAccent
                  ),
                  didChangeCount: (value){
                    if(value < 1){
                      Fluttertoast.showToast(msg: "The quantity cannot be less than 1");
                      return;
                    }
                    setState(() {
                      counterLimit = value;
                    });
                  },
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 8.0, top: 8.0),
              child: Text(
                widget.model!.itemTitle.toString(),
                textAlign: TextAlign.justify,
                style: const TextStyle(
                    fontWeight: FontWeight.bold, fontSize: 20, color: Colors.red),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 8.0, right: 8.0, top: 6.0),
              child: Text(
                widget.model!.longDescription.toString(),
                textAlign: TextAlign.justify,
                style:
                    const TextStyle(fontWeight: FontWeight.normal, fontSize: 15),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10.0),
              child: Text(
                "₹${widget.model!.price}",
                textAlign: TextAlign.justify,
                style: const TextStyle(
                    fontWeight: FontWeight.bold, fontSize: 30, color: Colors.red),
              ),
            ),
            const SizedBox(height: 30,),
          ],
        ),
      ),
    );
  }
}
