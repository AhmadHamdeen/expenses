import 'package:material_ui/material_ui.dart';

/// أيقونة ولون لكل فئة، تُستخدم في القائمة وأزرار الاختيار.
class CategoryStyle {
  const CategoryStyle({required this.icon, required this.color});

  final IconData icon;
  final Color color;

  /// شكل الفئة حسب اسمها، وللفئات غير المعروفة شكل عام.
  static CategoryStyle of(String category) {
    switch (category) {
      case 'طعام':
        return const CategoryStyle(
          icon: Icons.restaurant,
          color: Color(0xFFEF6C00),
        );
      case 'مواصلات':
        return const CategoryStyle(
          icon: Icons.directions_bus,
          color: Color(0xFF1565C0),
        );
      case 'فواتير':
        return const CategoryStyle(
          icon: Icons.receipt_long,
          color: Color(0xFF6A1B9A),
        );
      case 'تسوق':
        return const CategoryStyle(
          icon: Icons.shopping_bag,
          color: Color(0xFFAD1457),
        );
      case 'صحة':
        return const CategoryStyle(
          icon: Icons.local_hospital,
          color: Color(0xFF00838F),
        );
      case 'ترفيه':
        return const CategoryStyle(
          icon: Icons.sports_esports,
          color: Color(0xFF4527A0),
        );
      case 'تعليم':
        return const CategoryStyle(
          icon: Icons.school,
          color: Color(0xFF2E7D32),
        );
      case 'راتب':
        return const CategoryStyle(
          icon: Icons.account_balance_wallet,
          color: Color(0xFF2E7D32),
        );
      case 'عمل حر':
        return const CategoryStyle(
          icon: Icons.work_outline,
          color: Color(0xFF00695C),
        );
      case 'هدية':
        return const CategoryStyle(
          icon: Icons.card_giftcard,
          color: Color(0xFFC2185B),
        );
      default:
        return const CategoryStyle(
          icon: Icons.category,
          color: Color(0xFF546E7A),
        );
    }
  }
}
