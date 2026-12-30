import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';

class ToastDemo extends StatefulWidget {
  const ToastDemo({super.key});

  @override
  State<ToastDemo> createState() => _ToastDemoState();
}

class _ToastDemoState extends State<ToastDemo> {
  static const positions = {
    '左上': Alignment.topLeft,
    '顶部': Alignment.topCenter,
    '右上': Alignment.topRight,
    '左侧': Alignment.centerLeft,
    '居中': Alignment.center,
    '右侧': Alignment.centerRight,
    '左下': Alignment.bottomLeft,
    '底部': Alignment.bottomCenter,
    '右下': Alignment.bottomRight,
  };
  int seconds = 3;
  String message = '已归档';
  bool withAction = false;

  void show(Alignment alignment) {
    final duration = Duration(seconds: seconds);
    showTrToast(
      context,
      message.trim().isEmpty ? '已归档' : message,
      duration: duration,
      alignment: alignment,
      action: withAction
          ? SnackBarAction(
              label: '撤销',
              onPressed: () {
                if (!mounted) return;
                showTrToast(
                  context,
                  '已撤销',
                  alignment: alignment,
                  duration: duration,
                );
              },
            )
          : null,
    );
  }

  @override
  Widget build(BuildContext context) => TrColumn(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      TrInput(
        label: '提示内容',
        initialValue: message,
        onChanged: (value) => message = value,
      ),
      TrRow(
        title: const TrText('停留时间（秒）'),
        trailing: TrStepper(
          value: seconds,
          min: 1,
          max: 30,
          onChanged: (value) => setState(() => seconds = value),
        ),
      ),
      TrSwitch(
        '附带撤销操作',
        value: withAction,
        onChanged: (value) => setState(() => withAction = value),
      ),
      const TrText('点击位置显示提示，再次点击同一位置可替换内容。', variant: TrTextVariant.label),
      TrGrid(
        minWidth: 62,
        maxColumns: 3,
        gap: 8,
        children: [
          for (final position in positions.entries)
            TrButton(
              position.key,
              compact: true,
              style: position.value == Alignment.bottomCenter
                  ? TrButtonStyle.primary
                  : TrButtonStyle.secondary,
              onPressed: () => show(position.value),
            ),
        ],
      ),
      TrButton(
        '关闭全部提示',
        style: TrButtonStyle.ghost,
        onPressed: () => hideTrToast(context),
      ),
    ],
  );
}
