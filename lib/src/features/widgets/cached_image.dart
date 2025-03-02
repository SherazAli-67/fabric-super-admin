import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import 'loading_widget.dart';

class CachedImage extends StatelessWidget{
  final String imageUrl;
  final bool isSelected;
  final BoxFit? boxFit;
  const CachedImage({super.key, required this.imageUrl, this.isSelected = false, this.boxFit});
  @override
  Widget build(BuildContext context) {
    return CachedNetworkImage(
      imageUrl: imageUrl,
      fit: isSelected ? null: boxFit ?? BoxFit.fitWidth,
      progressIndicatorBuilder: (context, url, downloadProgress) => Platform.isIOS ?const  LoadingWidget(color: Colors.black,) :  Center(child: CircularProgressIndicator(value: downloadProgress.progress, color: Colors.black,)),
      errorWidget: (context, url, error) => const Icon(Icons.error),
    );
  }

}