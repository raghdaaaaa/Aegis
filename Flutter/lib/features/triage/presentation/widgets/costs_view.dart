import 'package:flutter/material.dart';

import 'package:aegis/core/widgets/app_card.dart';

class CostsView extends StatelessWidget {
  const CostsView({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppCard(
      padding: EdgeInsets.all(16),
      child: Text('Cost estimates are not provided by the prediction API.'),
    );
  }
}
