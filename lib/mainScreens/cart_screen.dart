import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shop_arena_users/global/global.dart';
import 'package:shop_arena_users/mainScreens/address_screen.dart';
import 'package:shop_arena_users/mainScreens/cart_item_design_widget.dart';
import 'package:shop_arena_users/models/items.dart';
import 'package:shop_arena_users/splashScreen/splash_screen.dart';
import 'package:shop_arena_users/widgets/appbar_cart_badge.dart';

import '../assistantMethods/cart_item_counter.dart';
import '../assistantMethods/total_amount.dart';

class CartScreen extends StatefulWidget {
  String? sellerUID;

  CartScreen({this.sellerUID});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  List<int>? itemQuantityList;
  double totalAmount = 0.0;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    totalAmount = 0;
    Provider.of<TotalAmount>(context, listen: false).showTotalAmountOfCartItems(0);
    itemQuantityList = cartMethods.seperateItemQuantitiesFromUserCartList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBarCartBadge(),
      floatingActionButton: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          const SizedBox(
            height: 10,
          ),
          FloatingActionButton.extended(
              onPressed: () {
                cartMethods.clearCart(context);
                Navigator.push(
                    context, MaterialPageRoute(builder: (c) => SplashScreen()));
              },
              heroTag: "btn1",
              icon: Icon(Icons.clear_all),
              label: const Text("Clear Cart", style: TextStyle(fontSize: 16))),
          FloatingActionButton.extended(
              onPressed: () {
                Navigator.push(context, MaterialPageRoute(builder: (c) => AddressScreen(
                  sellerUID: widget.sellerUID.toString(),
                  totalAmount: totalAmount.toDouble()
                )));
              },
              heroTag: "btn2",
              icon: Icon(Icons.navigate_next),
              label: const Text(
                "Checkout",
                style: TextStyle(fontSize: 16),
              )),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Container(
              color: Colors.black54,
              child: Consumer2<TotalAmount, CartItemCounter>(builder: (context, amountProvider, cartProvider, c){
                return Padding(
                  padding: const EdgeInsets.all(18.0),
                  child: Center(
                   child: cartProvider.count == 0 ? Container() : Text("Total Price: " + amountProvider.tAmount.toString(),
                   style: const TextStyle(
                     color: Colors.white,
                     letterSpacing: 2,
                     fontWeight: FontWeight.bold,
                     fontSize: 22
                   ),),
                  ),
                );
              }),
            ),
          ),
          StreamBuilder(
            stream: FirebaseFirestore.instance
                .collection("items")
                .where("itemID",
                    whereIn: cartMethods.seperateItemIDsFromUserCartList())
                .orderBy("publishedDate", descending: true)
                .snapshots(),
            builder: (context, AsyncSnapshot dataSnapshot) {
              if (dataSnapshot.hasData) {
                return SliverList(
                    delegate: SliverChildBuilderDelegate((context, index) {
                  Items model = Items.fromJson(dataSnapshot.data.docs[index]
                      .data() as Map<String, dynamic>);
                  if(index == 0){
                    totalAmount = 0;
                    totalAmount = totalAmount + (double.parse(model.price!) * itemQuantityList![index]);
                  }
                  else {
                    totalAmount = totalAmount + (double.parse(model.price!) * itemQuantityList![index]);
                  }
                  if(dataSnapshot.data.docs.length-1 == index){
                    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
                      Provider.of<TotalAmount>(context, listen: false).showTotalAmountOfCartItems(totalAmount);
                    });
                  }
                  return Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: CartItemDesignWidget(
                      model: model,
                      quantityNumber: itemQuantityList![index],
                    ),
                  );
                },
                childCount: dataSnapshot.data.docs.length,
                ));
              } else {
                return const SliverToBoxAdapter(
                  child: Center(
                    child: Text("No items exists in the cart"),
                  ),
                );
              }
            },
          )
        ],
      ),
    );
  }
}
