# 関数・命令定義リスト

### 📦️ mod_uploadFILE.as
POSTによるファイルアップロードを担うモジュール。
必要プラグイン `hspext.as`, `encode.as`
| 関数・命令名 | 種別 | 引数 | 出力 (戻り値) | スコープ |
| :--- | :--- | :--- | :--- | :--- |
| `#modinit` | 命令 | `str_1` (サーバーURL),<br>`str_2` (エンドポイント),<br>`str_3` (キー名),<br>`array_1` (チェック状態配列),<br>`array_2` (パス配列) | なし | global |
| `log_update` | 命令 | `str_1` (ログメッセージ) | なし | local |
| `generate_random_str()` | 関数 | `int_1` (生成する文字数) | `str` (ランダム文字列) | local |
| `curl_upload_POST()` | 関数 | `str_1` (URL),<br>`str_2` (キー名),<br>`str_3` (ファイルパス),<br>`int` (タイムアウト秒数) | `str` (実行結果JSON等) | global |
| `check_upload_file()` | 関数 | なし | `int` (検出ファイル数) | local |
| `read_json_str()` | 関数 | `str_1` (JSONデータ),<br>`str_2` (検索キー) | `str` (キーに対応する値) | local |
| `get_upload_id()` | 関数 | なし | `str` (アップロードID) | global |
| `post_request_upload()` | 関数 | `int_1` (mesboxのID),<br>`str_1` (ログ文字列変数) | `int` (実行結果) | global |

### 📦️ mod_requestAPI.as
GETによるAPIリクエストを担うモジュール。
必要プラグイン `hspinet.as`, `hspext.as`, `encode.as`
| 関数・命令名 | 種別 | 引数 | 出力 (戻り値) | スコープ |
| :--- | :--- | :--- | :--- | :--- |
| `#modinit` | 命令 | `str_1` (URL),<br>`str_2` (プロンプト),<br>`int_1`～`int_7` (各種設定値),<br>`str_3` (参照ファイル群のID),<br>`str_4` (出力先ディレクトリ) | なし | global |
| `curl_request_GET()` | 関数 | `str_1` (URL全文),<br> `int_1` (タイムアウト秒数) | `str` (レスポンス文字列) | global |
| `linebreak_encode()` | 関数 | `str_1` (元の文字列) | `str` (変換後文字列) | local |
| `job_status_check()` | 関数 | `str_1` (JSONデータ) | `int` (ステータス判定値) | local |
| `join_request_param()` | 関数 | `str_1` (API名),<br>`str_2` (プロンプト) | `str` (URLクエリ) | local |
| `read_json_str()` | 関数 | `str_1` (JSONデータ),<br>`str_2` (検索キー) | `str` (キーに対応する値) | local |
| `log_update` | 命令 | `str_1` (ログメッセージ) | なし | local |
| `request_get_setup()` | 関数 | `int_1` (mesboxのID),<br>`str_1` (ログ文字列変数) | `int` (実行結果) | global |

### 📦️ mod_ImageFileDraw.as
画像ファイルの描画を担うモジュール。
| 関数・命令名 | 種別 | 引数 | 出力 (戻り値) | スコープ |
| :--- | :--- | :--- | :--- | :--- |
| `scalable_image_draw()` | 関数 | `str_1` (画像パス),<br>`int_1` (描画座標X), <br>`int_2` (描画座標Y),<br> `int_3` (描画範囲の幅),<br>`int_4` (描画範囲の高さ) | `int` (実行結果) | global |

### 📋️ 技術的メモ
- exe化する場合は`hspext.dll`,`hspinet.dll`を同梱させる
- ドラッグ＆ドロップの動作に`DragAndDropModule.hsp`を使用している
    - 作者サイト(https://menyukko.ifdef.jp)
    - DLLは不要なので、hspのcommonフォルダに入れて使えば良い