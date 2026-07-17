import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import 'primary_button.dart';

/// Full-bleed error state with a soft illustrated icon and a retry action.
/// Used whenever a first load fails and there's no cached data to fall
/// back on.
class ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const ErrorView({
    super.key,
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  height: 108,
                  width: 108,
                  decoration: BoxDecoration(
                    color: AppColors.error.withOpacity(.07),
                    shape: BoxShape.circle,
                  ),
                ),
                Container(
                  height: 76,
                  width: 76,
                  decoration: BoxDecoration(
                    color: AppColors.error.withOpacity(.12),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: const Icon(
                    Icons.wifi_off_rounded,
                    color: AppColors.error,
                    size: 36,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              'Something went wrong',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 6),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 22),
            SizedBox(
              width: 180,
              child: PrimaryButton(
                label: 'Try Again',
                icon: Icons.refresh_rounded,
                outlined: true,
                onPressed: onRetry,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
