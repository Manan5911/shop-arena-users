import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import 'package:shop_arena_users/assistantMethods/cart_item_counter.dart';
import 'package:shop_arena_users/mainScreens/cart_screen.dart';
import 'package:shop_arena_users/widgets/title_text.dart';

import 'app_name_text.dart';

class AppBarCartBadge extends StatefulWidget with PreferredSizeWidget {
  PreferredSizeWidget? preferredSizeWidget;
  String? sellerUID;

  AppBarCartBadge({this.preferredSizeWidget, this.sellerUID});

  @override
  State<AppBarCartBadge> createState() => _AppBarCartBadgeState();

  @override
  // TODO: implement preferredSize
  Size get preferredSize => preferredSizeWidget == null
      ? Size(56, AppBar().preferredSize.height)
      : Size(56, 80 + AppBar().preferredSize.height);
}

class _AppBarCartBadgeState extends State<AppBarCartBadge> {
  @override
  Widget build(BuildContext context) {
    return AppBar(
      flexibleSpace: Container(
        decoration: const BoxDecoration(
            gradient: LinearGradient(
                colors: [
                  Colors.purple,
                  Colors.red,
                ],
                begin: FractionalOffset(0.0, 0.0),
                end: FractionalOffset(1.0, 0.0),
                stops: [0.0, 1.0],
                tileMode: TileMode.clamp)),
      ),
      automaticallyImplyLeading: true,
      title: Text("ShopArena",
          maxLines: 2,
          textAlign: TextAlign.center,
          style: GoogleFonts.montserrat(fontSize: 18, color: Colors.white)),
      centerTitle: true,
      actions: [
        Stack(
          children: [
            IconButton(
                onPressed: () {
                  int itemsInCart = Provider.of<CartItemCounter>(context, listen: false).count;
                  if(itemsInCart == 0){
                    Fluttertoast.showToast(msg: "Cart is empty!\nPlease first add some items to cart!");
                  }
                  else {
                    Navigator.push(context, MaterialPageRoute(builder: (c) => CartScreen(
                        sellerUID: widget.sellerUID
                    )));
                  }
                },
                icon: const Icon(
                  Icons.shopping_cart,
                  color: Colors.white,
                )),
            Positioned(
                child: Stack(
              children: [
                const Icon(
                  Icons.brightness_1,
                  size: 20,
                  color: Colors.deepPurpleAccent,
                ),
                Positioned(
                  top: 2,
                  right: 6,
                  child: Center(
                    child: Consumer<CartItemCounter>(
                      builder: (context, counter, c){
                        return Text(
                          counter.count.toString(),
                          style: const TextStyle(
                            color: Colors.white
                          ),
                        );
                      },
                    )
                  ),
                )
              ],
            ))
          ],
        )
      ],
    );
  }
}
