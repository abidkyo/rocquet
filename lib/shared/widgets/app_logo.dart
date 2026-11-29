import 'package:flutter_svg/svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rocquet/core/constants/app_constants.dart';
import 'package:rocquet/core/theme/theme_extension.dart';

// Rocquet logo.
class AppLogo extends StatelessWidget {
  const new({required this.size, super.key});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      AppConstants.iconPath,
      height: size,
      semanticsLabel: 'Rocquet Logo',
      colorFilter: ColorFilter.mode(
        context.colors.primary,
        BlendMode.srcIn,
      ),
    );
  }
}
