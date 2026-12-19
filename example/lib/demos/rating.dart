import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';

class RatingDemo extends StatefulWidget {
  const RatingDemo({super.key});
  @override
  State<RatingDemo> createState() => _RatingDemoState();
}

class _RatingDemoState extends State<RatingDemo> {
  int stars = 4;

  @override
  Widget build(BuildContext context) => Center(
    child: TrRating(value: stars, onChanged: (v) => setState(() => stars = v)),
  );
}
