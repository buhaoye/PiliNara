import 'package:PiliPlus/pages/setting/widgets/list_editor_dialog.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

void main() {
  Future<void> open(
    WidgetTester tester,
    List<String> items, {
    bool uid = false,
  }) async {
    await tester.pumpWidget(
      GetMaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                final result = await showDialog<List<String>>(
                  context: context,
                  builder: (_) => ListEditorDialog(
                    title: '过滤',
                    initialItems: items,
                    allowEdit: !uid,
                    itemLabel: uid ? 'UID' : '关键词',
                    keyboardType: uid
                        ? TextInputType.number
                        : TextInputType.text,
                  ),
                );
                if (result != null) {
                  items
                    ..clear()
                    ..addAll(result);
                }
              },
              child: const Text('打开'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('打开'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('筛选'));
    await tester.pumpAndSettle();
  }

  Future<void> search(WidgetTester tester, String query) async {
    await tester.enterText(find.byType(TextField).first, query);
    await tester.pumpAndSettle();
  }

  testWidgets('搜索按字面匹配，连续删除保留未命中项', (tester) async {
    final items = ['其他', 'Dota[12]', 'Dota', '老DOTA[3]', '末尾'];
    await open(tester, items);
    await search(tester, 'dota[');
    expect(find.byTooltip('删除'), findsNWidgets(2));
    for (var i = 0; i < 2; i++) {
      await tester.tap(find.byTooltip('删除').first);
      await tester.pumpAndSettle();
    }
    expect(find.text('没有匹配的结果'), findsOneWidget);
    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle();
    expect(items, ['其他', 'Dota', '末尾']);
  });

  testWidgets('搜索后编辑并清空搜索，保存完整列表', (tester) async {
    final items = ['原词', '目标', '末尾'];
    await open(tester, items);
    await search(tester, '目标');
    await tester.enterText(find.byType(TextField).last, '替换');
    await tester.tap(find.byTooltip('清空筛选'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('删除'), findsNWidgets(3));
    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle();
    expect(items, ['原词', '替换', '末尾']);
  });

  testWidgets('用户列表可搜名称或 UID，退出恢复新增输入框', (tester) async {
    final items = ['用户甲 (123)', '用户乙 (456)'];
    await open(tester, items, uid: true);
    await search(tester, '乙');
    expect(find.text(items.first), findsNothing);
    await search(tester, '123');
    expect(find.text(items.last), findsNothing);
    await tester.tap(find.byTooltip('退出筛选'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('删除'), findsNWidgets(2));
    expect(
      tester.widget<TextField>(find.byType(TextField)).keyboardType,
      TextInputType.number,
    );
  });
}
