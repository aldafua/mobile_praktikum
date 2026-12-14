import 'package:flutter/material.dart';

class WisataImage extends StatelessWidget {
  final String? imageUrl;
  final String fallbackAsset;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;

  const WisataImage({
    super.key,
    this.imageUrl,
    required this.fallbackAsset,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    const hijauMuda = Color(0xFFE8F5EE);
    const hijau = Color(0xFF176B52);

    Widget placeholder() {
      final isCompact = (height != null && height! < 90) || (width != null && width! < 90);
      return Container(
        width: width,
        height: height,
        color: hijauMuda,
        child: Center(
          child: isCompact
              ? const Icon(
                  Icons.landscape_outlined,
                  size: 28,
                  color: hijau,
                )
              : const Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.landscape_outlined,
                      size: 38,
                      color: hijau,
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Foto belum tersedia',
                      style: TextStyle(
                        fontSize: 11,
                        color: hijau,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
        ),
      );
    }

    Widget imageWidget;

    final rawUrl = imageUrl != null && imageUrl!.trim().isNotEmpty
        ? imageUrl!.trim()
        : (fallbackAsset.startsWith('http') ? fallbackAsset : null);

    // Wikimedia Commons menolak beberapa ukuran /thumb/ dari OpenTripMap (400 Bad Request),
    // gunakan URL file asli tanpa /thumb/ agar gambar selalu berhasil dimuat (HTTP 200).
    final targetUrl = rawUrl?.replaceFirstMapped(
      RegExp(r'/wikipedia/commons/thumb/(.+)/[^/]+$'),
      (match) => '/wikipedia/commons/${match.group(1)}',
    );

    if (targetUrl != null) {
      imageWidget = Image.network(
        targetUrl,
        width: width,
        height: height,
        fit: fit,
        headers: const {
          'User-Agent':
              'JelajahNusantara/1.0 (Android Mobile App; contact@jelajahnusantara.id)',
        },
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Container(
            width: width,
            height: height,
            color: hijauMuda,
            child: const Center(
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: hijau,
                ),
              ),
            ),
          );
        },
        errorBuilder: (_, __, ___) {
          // Jika URL gagal dan ada aset lokal terdaftar, coba aset lokal
          if (fallbackAsset.isNotEmpty && !fallbackAsset.startsWith('http')) {
            return Image.asset(
              fallbackAsset,
              width: width,
              height: height,
              fit: fit,
              errorBuilder: (_, __, ___) => placeholder(),
            );
          }
          return placeholder();
        },
      );
    } else if (fallbackAsset.isNotEmpty && !fallbackAsset.startsWith('http')) {
      imageWidget = Image.asset(
        fallbackAsset,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, __, ___) => placeholder(),
      );
    } else {
      imageWidget = placeholder();
    }

    if (borderRadius != null) {
      return ClipRRect(
        borderRadius: borderRadius!,
        child: imageWidget,
      );
    }

    return imageWidget;
  }
}
