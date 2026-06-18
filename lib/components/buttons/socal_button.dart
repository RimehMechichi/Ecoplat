import 'package:flutter/material.dart';

class SocalButton extends StatelessWidget {

  final Color borderColor; // border color
  final Color textColor; // text color
  final String text;
  final Widget icon;
  final GestureTapCallback press;

  const SocalButton({
    super.key,

    required this.icon,
    required this.press,
    required this.text,
    this.borderColor = Colors.transparent,
    this.textColor = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    const padding = EdgeInsets.symmetric(horizontal: 16, vertical: 8);

    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          padding: padding,
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          side: BorderSide(color: borderColor, width: 2), // border color
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(8)),
          ),
        ),
        onPressed: press,
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              height: 32,
              width: 32,

              child: icon,
            ),
            const Spacer(flex: 2),
            Text(
              text.toUpperCase(),
              style: Theme.of(context).textTheme.bodySmall!.copyWith(
                  color: Colors.black,

              ),
            ),
            const Spacer(flex: 3),
          ],
        ),
      ),
    );
  }
}
