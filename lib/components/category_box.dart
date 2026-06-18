import 'package:flutter/material.dart';


class CategoryBox extends StatelessWidget {
  final String name;
  final Color backgroundColor;
  final Color textColor;
  const CategoryBox({super.key, required this.name, required this.backgroundColor, required this.textColor});

  @override
  Widget build(BuildContext context) {
    return    Container(
      height: 10 ,
      padding: EdgeInsets.all(10.0),
      decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: const BorderRadius.all(Radius.circular(4))),
      child: Text(
        name,
        style: Theme.of(context)
            .textTheme
            .labelSmall!
            .copyWith(color: textColor),
      ),
    );
  }
}
