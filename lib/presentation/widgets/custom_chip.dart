import 'package:flutter/material.dart';
import 'package:cldadmin/config/app_color.dart';

class CustomChip extends StatelessWidget {
  final String label;
  final String? selected;
  final Function(String) onChanged;
  const CustomChip({
    super.key,
    required this.label,
    this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      backgroundColor: AppColor.darkGray,
      selectedColor: AppColor.accentBlue,
      showCheckmark: false,
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20.0),
        side: BorderSide(
          color: selected == label ? AppColor.primary : Colors.white24,
        ),
      ),
      label: Text(label.toUpperCase()),
      selected:
          selected != null && selected?.toLowerCase() == label.toLowerCase(),
      onSelected: (_) => onChanged(label.toLowerCase()),
    );
  }
}
