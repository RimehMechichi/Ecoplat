import 'package:flutter/material.dart';

import '../core/constants/constants.dart';

class CategoryTag extends StatelessWidget {
  final String name;
  const CategoryTag({super.key, required this.name});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: defaultPadding / 2,
        vertical: defaultPadding / 4,
      ),
      decoration: BoxDecoration(
        color: accentColor.withValues(alpha: 0.2),
        borderRadius: const BorderRadius.all(Radius.circular(4)),
      ),
      child: Text(
        name.toUpperCase(),
        style: Theme.of(context).textTheme.labelSmall!.copyWith(
          color: accentColor,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
