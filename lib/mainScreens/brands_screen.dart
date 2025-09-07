import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:provider/provider.dart';
import 'package:shop_arena_users/models/sellers.dart';
import '../consts/app_colors.dart';
import '../global/global.dart';
import '../models/brands.dart';
import '../providers/theme_provider.dart';
import '../widgets/app_name_text.dart';
import '../widgets/brands_ui_widget.dart';
import '../widgets/subtitle_text.dart';
import '../widgets/text_delegate_header.dart';

class BrandsScreen extends StatefulWidget {

  Sellers? model;

  BrandsScreen({super.key, this.model});

  @override
  State<BrandsScreen> createState() => _BrandsScreenState();
}

class _BrandsScreenState extends State<BrandsScreen> {
  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    return Scaffold(
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Image.asset("assets/images/bag/shopping_cart.png"),
        ),
        title: const AppNameTextWidget(),
        automaticallyImplyLeading: true,
      ),
      body: CustomScrollView(
        slivers: [
          SliverPersistentHeader(
            pinned: true, delegate: TextDelegateHeader(title: "${widget.model!.name}'s Items"),),
          StreamBuilder(
            stream: FirebaseFirestore.instance.collection("sellers").doc(
                widget.model!.uid.toString())
                .collection("brands")
                .orderBy("publishedDate", descending: true)
                .snapshots(),
            builder: (context, AsyncSnapshot dataSnapshot) {
              if (dataSnapshot.hasData) { // if brands exist
                //display brands
                return SliverStaggeredGrid.countBuilder(
                    crossAxisCount: 1,
                    staggeredTileBuilder: (c) => const StaggeredTile.fit(1),
                    itemBuilder: (context, index) {
                      Brands brandsModel = Brands.fromJson(dataSnapshot.data.docs[index].data() as Map<String, dynamic>);
                      return BrandsUiWidget(model: brandsModel);
                    },
                    itemCount: dataSnapshot.data.docs.length);
              }
              else {
                return const SliverToBoxAdapter(
                    child: Center(child: Text("No Brands Available")));
              }
            },)
        ],
      ),
    );
  }
}
