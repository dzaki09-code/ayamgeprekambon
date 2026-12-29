import 'package:material_ui/material_ui.dart';

import '../utils/app_colors.dart';
import 'logo_widget.dart';

/// Header maroon seragam untuk seluruh section Admin agar konsisten dengan tab Pesanan.
class AdminHeaderBar extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget? trailing;

  const AdminHeaderBar({
    super.key,
    required this.title,
    this.subtitle = 'Ayam Geprek Ambon',
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        16,
        MediaQuery.of(context).padding.top + 14,
        16,
        18,
      ),
      decoration: const BoxDecoration(
        color: AppColors.maroon,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      child: Row(
        children: [
          const LogoWidget(size: 44),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.white70,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: AppColors.white,
                  ),
                ),
              ],
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}
