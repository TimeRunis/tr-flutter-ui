import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';

class TreeDemo extends StatefulWidget {
  const TreeDemo({super.key});
  @override
  State<TreeDemo> createState() => _TreeDemoState();
}

class _TreeDemoState extends State<TreeDemo> {
  Set<int> expanded = {1};
  int? selected = 2;

  @override
  Widget build(BuildContext context) => TrTree<int>(
    nodes: const [
      TrTreeNode(
        1,
        '设计资源',
        children: [TrTreeNode(2, '基础色板'), TrTreeNode(3, '图标集')],
      ),
      TrTreeNode(4, '开发文档', children: [TrTreeNode(5, '快速开始')]),
    ],
    expanded: expanded,
    onExpanded: (v) => setState(() => expanded = v),
    selected: selected,
    onSelected: (v) => setState(() => selected = v),
  );
}
