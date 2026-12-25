import 'package:flutter/material.dart';
import 'package:lifeclient/core/theme/app_colors.dart';
import 'package:lifeclient/product/package/image/custom_network_image.dart';
import 'package:lifeclient/product/package/picked_file/picked_file.dart';
import 'package:lifeclient/product/widget/button/close_icon_button.dart';

/// Bir görseli Hero animasyonuyla tam ekran açar; zoom destekler.
///
/// Kaynak widget aynı [heroTag] ile bir [Hero] içine sarılmalıdır.
/// [imageFile] verilirse yerel dosya, verilmezse [imageUrl] gösterilir.
@immutable
final class HeroPhotoViewPage extends StatelessWidget {
  const HeroPhotoViewPage({
    required this.heroTag,
    this.imageUrl,
    this.imageFile,
    super.key,
  });

  final Object heroTag;
  final String? imageUrl;
  final PickedPhoto? imageFile;

  static Future<void> show(
    BuildContext context, {
    required Object heroTag,
    String? imageUrl,
    PickedPhoto? imageFile,
  }) {
    return Navigator.of(context).push(
      PageRouteBuilder<void>(
        opaque: false,
        barrierColor: AppColors.navy900,
        pageBuilder: (context, animation, secondaryAnimation) =>
            HeroPhotoViewPage(
              heroTag: heroTag,
              imageUrl: imageUrl,
              imageFile: imageFile,
            ),
        transitionsBuilder: (context, animation, secondaryAnimation, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          Positioned.fill(
            child: InkWell(
              onTap: () => Navigator.of(context).pop(),
              child: Center(
                child: Hero(
                  tag: heroTag,
                  child: InteractiveViewer(
                    child: imageFile != null
                        ? Image.memory(imageFile!.bytes)
                        : CustomNetworkImage(imageUrl: imageUrl),
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Align(
              alignment: Alignment.topRight,
              child: const CloseIconButton(color: AppColors.white),
            ),
          ),
        ],
      ),
    );
  }
}
