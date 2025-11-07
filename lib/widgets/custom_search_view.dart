import 'package:flutter/material.dart';

class CustomSearchView extends StatelessWidget {
  final String placeholder;
  final String searchIcon;
  final Color backgroundColor;
  final Color borderColor;
  final double borderRadius;
  final EdgeInsetsGeometry contentPadding;
  final TextEditingController? controller;
  final Function(String)? onChanged;

  const CustomSearchView({
    Key? key,
    required this.placeholder,
    required this.searchIcon,
    required this.backgroundColor,
    required this.borderColor,
    required this.borderRadius,
    required this.contentPadding,
    this.controller,
    this.onChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: borderColor),
      ),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        decoration: InputDecoration(
          hintText: placeholder,
          prefixIcon: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Image.asset(searchIcon),
          ),
          border: InputBorder.none,
          contentPadding: contentPadding,
        ),
      ),
    );
  }
}