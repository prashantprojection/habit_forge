import 'package:material_ui/material_ui.dart';
import 'package:habit_forge/utils/app_colors.dart';

class CartoonCard extends StatelessWidget {
  final Widget child;

  const CartoonCard({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bool isDarkMode = theme.brightness == Brightness.dark;
    
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: AppColors.getCardGradient(context),
        ),
        boxShadow: [
          BoxShadow(
            color: isDarkMode 
                ? Colors.black.withValues(alpha: 0.3)
                : Colors.black.withValues(alpha: 0.08),
            blurRadius: isDarkMode ? 8 : 12,
            offset: const Offset(0, 4),
            spreadRadius: isDarkMode ? 0 : 2,
          ),
          if (!isDarkMode)
            BoxShadow(
              color: Colors.amber.withValues(alpha: 0.05),
              blurRadius: 20,
              offset: const Offset(0, 8),
              spreadRadius: 4,
            ),
        ],
        border: Border.all(
          color: isDarkMode 
              ? AppColors.darkAccent.withValues(alpha: 0.2)
              : AppColors.lightAccent.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18.0),
        child: child,
      ),
    );
  }
}
