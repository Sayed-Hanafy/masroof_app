import 'package:flutter/material.dart';
import 'package:masroof_app/core/constants/app_colors.dart';

class SearchTextbox extends StatelessWidget {
  const SearchTextbox({
    super.key,
    this.hintText,
    this.controller,
    this.onChanged,
  });

  final String? hintText;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      onChanged: onChanged,
      style: Theme.of(context).textTheme.displaySmall!.copyWith(fontSize: 16),
      decoration: InputDecoration(
        filled: true,
        fillColor: AppLightColors.wightColor,
        suffixIcon: Icon(Icons.search, color: AppLightColors.primaryColor),
        errorStyle: const TextStyle(color: Colors.white),
        hintText: hintText,
        hintTextDirection: TextDirection.rtl,
        alignLabelWithHint: true,
        border: OutlineInputBorder(
          borderSide: BorderSide(color: AppLightColors.strokeColor, width: 0.5),
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}
