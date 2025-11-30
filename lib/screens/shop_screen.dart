import 'package:flutter/material.dart';

class ShopScreen extends StatelessWidget {
  const ShopScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // TODO: Hook up in_app_purchase & real subscription logic
    return Scaffold(
      appBar: AppBar(title: const Text('ショップ / サブスクリプション')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Card(
              child: ListTile(
                title: const Text('プレミアムプラン'),
                subtitle: const Text('広告なし / デイリー無制限 / テーマ変更 など'),
                trailing: ElevatedButton(
                  onPressed: () {
                    // TODO: Start purchase flow
                  },
                  child: const Text('登録する'),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              '※ここに料金や機能の詳細、利用規約へのリンクなどを追加',
              style: TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
