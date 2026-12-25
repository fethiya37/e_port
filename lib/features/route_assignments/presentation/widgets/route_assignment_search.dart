import 'package:flutter/material.dart';

import '../../../../core/brand_colors.dart';
import '../route_assignment_strings.dart';

class RouteAssignmentSearch extends StatelessWidget {
  const RouteAssignmentSearch({
    super.key,
    required this.controller,
    required this.loading,
    required this.onSearch,
    this.onReturnToOwnVehicle,
    this.ownPlate,
    this.showReturnToOwnVehicle = false,
  });

  final TextEditingController controller;
  final bool loading;
  final VoidCallback onSearch;
  final VoidCallback? onReturnToOwnVehicle;
  final String? ownPlate;
  final bool showReturnToOwnVehicle;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, child) {
        final plate = value.text.trim().toUpperCase();

        final canSearch = !loading && plate.isNotEmpty;

        final showOwnButton =
            onReturnToOwnVehicle != null &&
            (showReturnToOwnVehicle || (ownPlate != null && plate != ownPlate));

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              constraints: const BoxConstraints(minHeight: 49),
              padding: const EdgeInsets.fromLTRB(12, 5, 5, 5),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(11),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.search_rounded,
                    size: 22,
                    color: EportBrandColors.textSecondary,
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: TextField(
                      controller: controller,
                      enabled: !loading,
                      textInputAction: TextInputAction.search,
                      textCapitalization: TextCapitalization.characters,
                      onSubmitted: (_) {
                        if (canSearch) onSearch();
                      },
                      cursorColor: EportBrandColors.primary,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: EportBrandColors.textPrimary,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                      decoration: InputDecoration(
                        hintText: RouteAssignmentStrings.plateHint,
                        hintStyle: const TextStyle(
                          fontSize: 12,
                          color: EportBrandColors.textSecondary,
                        ),
                        filled: false,
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 12,
                        ),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        disabledBorder: InputBorder.none,
                        errorBorder: InputBorder.none,
                        focusedErrorBorder: InputBorder.none,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: canSearch ? onSearch : null,
                    style: FilledButton.styleFrom(
                      backgroundColor: EportBrandColors.primary,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: EportBrandColors.primary
                          .withValues(alpha: 0.55),
                      disabledForegroundColor: Colors.white,
                      minimumSize: const Size(70, 40),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      textStyle: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: loading
                        ? const SizedBox(
                            width: 17,
                            height: 17,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : Text(RouteAssignmentStrings.search),
                  ),
                ],
              ),
            ),
            if (showOwnButton) ...[
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: loading ? null : onReturnToOwnVehicle,
                  icon: const Icon(Icons.directions_car_outlined, size: 18),
                  label: Text(RouteAssignmentStrings.returnToMyVehicle),
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.white,
                    backgroundColor: Colors.white.withValues(alpha: 0.12),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    textStyle: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(9),
                      side: BorderSide(
                        color: Colors.white.withValues(alpha: 0.22),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}
