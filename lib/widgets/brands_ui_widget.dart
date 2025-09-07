import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:provider/provider.dart';
import '../global/global.dart';
import '../mainScreens/items_screen.dart';
import '../models/brands.dart';
import '../providers/theme_provider.dart';
import '../splashScreen/splash_screen.dart';

class BrandsUiWidget extends StatefulWidget {
  Brands? model;

  BrandsUiWidget({super.key, this.model});

  @override
  State<BrandsUiWidget> createState() => _BrandsUiWidgetState();
}

class _BrandsUiWidgetState extends State<BrandsUiWidget> {
  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    return GestureDetector(
      onTap: (){
        Navigator.push(context, MaterialPageRoute(builder: (c) => ItemsScreen(
          model: widget.model
        )));
      },
      child: Card(
        elevation: 10,
        // shadowColor: Colors.black,
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: SizedBox(
            height: 270,
            width: MediaQuery.of(context).size.width,
            child: Column(
              children: [
                ClipRRect(child: Image.network(widget.model!.thumbnailUrl.toString(), height: 220, fit: BoxFit.cover), borderRadius: BorderRadius.circular(40),),
                const SizedBox(height: 1),
                Text(
                  widget.model!.brandTitle.toString(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                    letterSpacing: 3,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
