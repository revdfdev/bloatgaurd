// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../data/models/bloat_entry.dart';

class SafetyBadge extends StatelessWidget {
  const SafetyBadge({
    super.key,
    required this.safety,
    this.compact = false,
  });

  final SafetyLevel safety;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors =
        Theme.of(context).extension<SafetyColors>() ?? SafetyColors.light;
    final (color, icon, shortLabel) = switch (safety) {
      SafetyLevel.recommended => (
          colors.recommended,
          Icons.check_circle,
          'Recommended',
        ),
      SafetyLevel.safe => (
          colors.safe,
          Icons.verified_outlined,
          'Safe',
        ),
      SafetyLevel.caution => (
          colors.caution,
          Icons.warning_amber_rounded,
          'Caution',
        ),
      SafetyLevel.unsafe => (
          colors.unsafe,
          Icons.dangerous_outlined,
          'Not Safe',
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              compact ? shortLabel : safety.translationKey.tr,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
