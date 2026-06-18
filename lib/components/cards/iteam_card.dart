import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../core/constants/constants.dart';
import '../small_dot.dart';

class ItemCard extends StatelessWidget {
  const ItemCard({
    super.key,
    required this.title,
    required this.description,
    required this.image,
    required this.foodType,
    required this.price,
    required this.oldPrice,

    required this.press,
  });

  final String? title, description, image, foodType, price, oldPrice;

  final VoidCallback press;

  @override
  Widget build(BuildContext context) {
    debugPrint("IMAGE SRC :: $image");
    TextStyle textStyle = Theme.of(context).textTheme.labelLarge!.copyWith(
      color: titleColor.withValues(alpha: 0.64),
      fontWeight: FontWeight.normal,
    );
    return InkWell(
      borderRadius: const BorderRadius.all(Radius.circular(8)),
      onTap: press,
      child: Padding(
        padding: const EdgeInsets.all(5.0),
        child: SizedBox(
          height: 110,
          child: Row(
            children: [
              AspectRatio(
                aspectRatio: 1,
                child: ClipRRect(
                  borderRadius: const BorderRadius.all(Radius.circular(8)),
                  child: CachedNetworkImage(
                    imageUrl: image ?? "",
                    fit: BoxFit.cover,
                    placeholder: (context, url) =>
                        const Center(child: CircularProgressIndicator()),
                    errorWidget: (context, url, error) =>
                        const Icon(Icons.error),
                  ),
                ),
              ),

              const SizedBox(width: defaultPadding),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title!,
                      maxLines: 1,
                      style: Theme.of(
                        context,
                      ).textTheme.titleLarge!.copyWith(fontSize: 18),
                    ),
                    Text(
                      description!,
                      style: Theme.of(context).textTheme.bodyMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Row(
                      children: [
                        const Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: defaultPadding / 2,
                          ),
                          child: SmallDot(),
                        ),
                        Text(foodType!, style: textStyle),
                        const Spacer(),
                        Text(
                          "$oldPrice DT",
                          style: Theme.of(context).textTheme.labelLarge!
                              .copyWith(
                                color: Colors.red,
                                decoration: TextDecoration.lineThrough,
                                decorationColor: Colors.red,
                              ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          "$price DT",
                          style: Theme.of(
                            context,
                          ).textTheme.labelLarge!.copyWith(color: primaryColor),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
