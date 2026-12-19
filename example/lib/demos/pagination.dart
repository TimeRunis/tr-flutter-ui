import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';

class PaginationDemo extends StatefulWidget {
  const PaginationDemo({super.key});
  @override
  State<PaginationDemo> createState() => _PaginationDemoState();
}

class _PaginationDemoState extends State<PaginationDemo> {
  int page = 3;

  @override
  Widget build(BuildContext context) => TrPagination(
    page: page,
    pageCount: 12,
    onChanged: (v) => setState(() => page = v),
  );
}
