import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:mitech/theme.dart';
import 'package:mitech/widgets/crow.dart';

/// Imagem da notícia. Mostra o corvo enquanto carrega, quando a notícia não
/// tem imagem e quando ela não pode ser baixada.
class Thumbnail extends StatelessWidget {
  final String? imageUrl;
  final double? width;
  final double height;

  const Thumbnail(this.imageUrl, {super.key, this.width, required this.height});

  @override
  Widget build(BuildContext context) {
    final url = imageUrl;
    final placeholder = Container(
      color: AppColors.paleGreen,
      alignment: Alignment.center,
      child: Crow(size: height * 0.5, color: AppColors.moss),
    );

    return SizedBox(
      width: width,
      height: height,
      child: url == null || url.isEmpty
          ? placeholder
          : CachedNetworkImage(
              imageUrl: url,
              fit: BoxFit.cover,
              placeholder: (context, url) => placeholder,
              errorWidget: (context, url, error) => placeholder,
            ),
    );
  }
}
