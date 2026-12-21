import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import '../config/app_info.dart';

class AppLogo extends StatelessWidget {
  final double size;
  const AppLogo({super.key, this.size = 160});

  @override
  Widget build(BuildContext context) {
    final isSvg = kLogoAsset.toLowerCase().endsWith('.svg');
    return isSvg
        ? SvgPicture.asset(kLogoAsset, width: size)
        : Image.asset(kLogoAsset, width: size);
  }
}