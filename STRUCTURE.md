# OSAGE UI 構成

読み込み順に依存する。共有テーブル S を介して連携し、各モジュールは S に自分の担当を登録するだけ（他モジュールの内部は触らない）。

## 層

```
土台:  base/       theme → core → anim → assetdata → input → storage
部品:  elements/   kit → basics / toggle / slider / textbox / dropdown / keybind / colorpicker
外枠:  ui/         window → main
```

フォルダーは全てリポジトリ直下（README.md と同じ階層）。ルート直下のファイルは main.lua（ローダー）・standalone.lua・README.md・STRUCTURE.md のみ。

## モジュール一覧

| ファイル | 役割 | 提供するもの | 依存 |
|---|---|---|---|
| theme.lua | 3パレットとテーマ切替 | S.Theme | なし |
| core.lua | 生成・図形・補間・画像解決 | S.Core, S.Tween, S.Delay, S.Safe | theme |
| anim.lua | 出現・移動・拡縮アニメ | S.Anim | core |
| assetdata.lua | 埋め込み画像2枚のデータ | S.Asset, S.AssetIcon | なし |
| input.lua | ドラッグとキー入力の集約 | S.Input | core |
| storage.lua | 設定の保存・読込・プロファイル | S.Store | core |
| kit.lua | 部品の登録簿と共通部品API | S.Elements | core, storage |
| basics.lua | ラベル/段落/節/ボタン/コード | 部品5種 | kit |
| toggle.lua | スイッチ | 部品1種 | kit |
| slider.lua | スライダー/進捗バー | 部品2種 | kit |
| textbox.lua | 文字・数値入力 | 部品1種 | kit |
| dropdown.lua | 単一/複数選択リスト | 部品2種 | kit |
| keybind.lua | キー割り当て（実行/切替/長押し） | 部品1種 | kit, input |
| colorpicker.lua | 色選択 | 部品1種 | kit |
| window.lua | 窓・タブ・検索・プロンプト | CreateWindow | 全部 |
| main.lua | 公開API（窓生成/テーマ/プロファイル/終了） | 返り値 Lib | window |

## 規則

- 部品は全て S.Elements に登録され、kit の共通API（依存表示・ツールチップ・表示切替）を通る
- 状態保存は S.Store 経由のみ。部品は直接ファイルを触らない
- main.lua（ルート）はローダー。モジュールを検証付きで並列取得し、ディスクにキャッシュする
