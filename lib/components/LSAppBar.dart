import 'package:flutter/material.dart';
import 'package:nb_utils/nb_utils.dart';

import '../utils/LSColors.dart';

class LSAppBar extends StatelessWidget {
  final String title;
  final List<Widget>? actions;
  final bool showBack; // Changed to non-nullable with default
  final VoidCallback? onBackPressed;

  const LSAppBar({
    Key? key, 
    required this.title, 
    this.actions, 
    this.showBack = false, // Default to false
    this.onBackPressed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            if (showBack) // Always show if showBack is true
              Padding(
                padding: EdgeInsets.only(top: 24, left: 8, right: 8, bottom: 8),
                child: IconButton(
                  icon: Icon(Icons.arrow_back, color: white),
                  onPressed: onBackPressed ?? () {
                    // Always try to pop if there's a route
                    if (Navigator.canPop(context)) {
                      Navigator.pop(context);
                    }
                    // If can't pop (root page), you could navigate to home or do nothing
                  },
                ),
              ),

            Padding(
              padding: EdgeInsets.only(
                top: 24, 
                left: showBack ? 0 : 8, // Adjust padding based on back button
                right: 16, 
                bottom: 8
              ),
              child: Text(title, style: boldTextStyle(color: white, size: 20)),
            ),
          ],
        ),

        Row(children: actions ?? []),
      ],
    );
  }
}