import 'package:flutter/material.dart';

import '../../../core/theme/colors.dart';
import '../../../core/theme/dimens.dart';

class FoodXSearchBar extends StatelessWidget {
  final String hintText;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onVoicePressed;
  final VoidCallback? onClear;
  final FocusNode? focusNode;
  final VoidCallback? onTap;
  final ValueChanged<String>? onSubmitted;
  final Widget? prefixIcon;

  const FoodXSearchBar({
    super.key,
    this.hintText = 'Search dishes, restaurants...',
    this.controller,
    this.onChanged,
    this.onVoicePressed,
    this.onClear,
    this.focusNode,
    this.onTap,
    this.onSubmitted,
    this.prefixIcon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: FoodXDimens.inputHeight,
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        onTap: onTap,
        onSubmitted: onSubmitted,
        onChanged: onChanged,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: hintText,
          prefixIcon:
              prefixIcon ??
              const Icon(Icons.search, color: FoodXColors.textMutedLight),
          suffixIcon: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (onClear != null)
                IconButton(
                  icon: const Icon(Icons.close, size: 20),
                  color: FoodXColors.textMutedLight,
                  onPressed: onClear,
                ),
              if (onVoicePressed != null)
                IconButton(
                  icon: const Icon(Icons.mic_none, size: 24),
                  color: FoodXColors.flame,
                  onPressed: onVoicePressed,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
