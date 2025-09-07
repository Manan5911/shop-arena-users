import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/cupertino.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:provider/provider.dart';
import 'package:shop_arena_users/assistantMethods/cart_item_counter.dart';
import 'package:shop_arena_users/global/global.dart';

class CartMethods {
  addItemToCart(String? itemId, int itemCounter, BuildContext context){

    List<String>? tempList = sharedPreferences!.getStringList("userCart");
    tempList!.add(itemId.toString() + ":" + itemCounter.toString());

    // save to firestore database
    FirebaseFirestore.instance.collection("users").doc(sharedPreferences!.getString("uid")).update({
      "userCart": tempList
    }).then((value){
      Fluttertoast.showToast(msg: "Item added successfullly!");

      // save to local
      sharedPreferences!.setStringList("userCart", tempList);

      Provider.of<CartItemCounter>(context, listen: false).showCartListItemsNumber();

      // seperateItemQuantitiesFromUserCartList();
    });
  }

  clearCart(BuildContext context){
   sharedPreferences!.setStringList("userCart", ["initialValue"]);
   List<String>? emptyCartList = sharedPreferences!.getStringList("userCart");

   FirebaseFirestore.instance.collection("users").doc(sharedPreferences!.getString("uid")).update({
     "userCart": emptyCartList
   }).then((value){
     // update item badge number
     Provider.of<CartItemCounter>(context, listen: false).showCartListItemsNumber();
   });
  }

  seperateItemIDsFromUserCartList(){
    List<String>? userCartList = sharedPreferences!.getStringList("userCart");
    List<String> itemsIDList = [];
    for(int i=1; i<userCartList!.length; i++){
      String item = userCartList[i].toString();
      var lastCharacterPositionOfItemBeforeColon = item.lastIndexOf(":");
      String getItemID = item.substring(0, lastCharacterPositionOfItemBeforeColon);
      itemsIDList.add(getItemID);
    }
    return itemsIDList;
  }

  seperateItemQuantitiesFromUserCartList(){
    List<String>? userCartList = sharedPreferences!.getStringList("userCart");
    List<int> itemsQuanititiesList = [];
    for(int i=1; i<userCartList!.length; i++){
      String item = userCartList[i].toString();
      var colonAndAfterCharacterList = item.split(":").toList();
      var quantityNumber = int.parse(colonAndAfterCharacterList[1].toString());
      itemsQuanititiesList.add(quantityNumber);
    }
    print("itemsIDList = ");
    print(itemsQuanititiesList);
    return itemsQuanititiesList;
  }

  seperateOrderItemIDs(productIDs){
    List<String>? userCartList = List<String>.from(productIDs);
    List<String> itemsIDList = [];
    for(int i=1; i<userCartList.length; i++){
      String item = userCartList[i].toString();
      var lastCharacterPositionOfItemBeforeColon = item.lastIndexOf(":");
      String getItemID = item.substring(0, lastCharacterPositionOfItemBeforeColon);
      itemsIDList.add(getItemID);
    }
    return itemsIDList;
  }

  seperateOrderItemQuantities(productIDs){
    List<String>? userCartList = List<String>.from(productIDs);
    List<String> itemsQuanititiesList = [];
    for(int i=1; i<userCartList.length; i++){
      String item = userCartList[i].toString();
      var colonAndAfterCharacterList = item.split(":").toList();
      var quantityNumber = int.parse(colonAndAfterCharacterList[1].toString());
      itemsQuanititiesList.add(quantityNumber.toString());
    }
    print("itemsIDList = ");
    print(itemsQuanititiesList);
    return itemsQuanititiesList;
  }
}