[English](installation.md) · [简体中文](installation.zh-CN.md) · [日本語](installation.ja.md) · [README](../README.ja.md)

# Steam Frame · 診断とインストール手順

> [!WARNING]
> **自動インストーラーとアンインストーラーは GPT が作成したもので、Steam Frame の実機ではまだテストしていません。使用には十分ご注意ください。**
>
> **自動ロールバックは自動インストール中に限られます。** `install.sh` が終了時の処理を登録した後にエラーで終了すると、本プロジェクトの上書き設定を削除して元のサービスの再起動を試みます。復旧に失敗する場合があります。手動導入、アンインストール、Wi-Fi 接続の失敗、その後の再起動では作動しません。
>
> 自宅の Wi-Fi または本体端末を使える状態にしてください。電源断や強制終了時には復元処理が実行されない場合があります。サービスが起動しても接続できたとは限りません。未知のハッシュでは、上書き設定のまま未修正のコピーが起動することがあります。

[SteamOS 0.5.11 · 20261201.6121205](validation.md)

すでに復旧している場合は再導入不要です。配信を停止し、自宅の Wi-Fi または本体端末を利用してください。サービスの再起動で専用回線が切断されます。手動と自動のどちらか一方を選んでください。

## 互換性の確認

本体で元のプログラムの SHA-256 を確認し、以下と異なる場合は中止してください。診断スクリプトはリポジトリのルートから実行できます。検証時は wlanap がなく、10 秒間にほぼ 1 コアを使用していました。

```sh
sha256sum /usr/bin/softapmanager
```

```text
8ddda336ddef4075737ead9178fb7a09bd55c085032b230f479171da597528c0
```

```sh
bash scripts/diagnose.sh
```

## [手動適用パッチ (.zip)](../manual/sf6-linkfix-manual.zip)

実機で使用したパッチを展開し、2 ファイルを下表の場所に配置します。必要なディレクトリは root:root、0755 で作成してください。既存の設定や元のプログラムは上書きしないでください。

| 本体の配置先 | 権限 |
| --- | --- |
| `/var/lib/sf6-exp/prepare-softapmanager-boundsfix.sh` | root:root · 0755 |
| `/etc/systemd/system/softapmanager.service.d/zz-sf6-boundsfix.conf` | root:root · 0644 |

配置後、本体を再起動します。準備スクリプトはサービス起動時に実行されます。ZIP に GPT 作成の自動インストーラーとアンインストーラーは含まれません。

## 自動インストール（任意）

本体上のリポジトリ直下で、内容を確認してから sudo を使用します。Bash、systemd、coreutils、flock、iw が必要です。元ファイルのハッシュを確認し、失敗時には復元を試みます。

自動インストーラーは DSH の元の手動版に含まれる 2 ファイルの SHA-256 を照合し、変更せずにコピーします。元の設定は既存の `ExecStartPre` をリセットするため、必要な起動前処理がないか事前に確認してください。

```sh
sudo bash scripts/install.sh
```

## 動作確認

Steam の接続状態と wlanap の 6 GHz 動作を確認し、再起動後も確認してください。認証情報を含むログは共有しないでください。

## 削除

手動で削除するには、以下のコマンドで本プロジェクトの設定だけを無効にします。ExecStart が /usr/bin/softapmanager に戻ったことを確認してから関連ファイルを整理してください。自動復元に失敗した場合もこの手順を使用できます。

復元に失敗したら再インストールを繰り返さず、下記の設定パスを確認してください。本プロジェクトの設定ファイルがなければ名前変更を省略し、既存の `.disabled` ファイルは上書きしないでください。実行中のプログラムが `/usr/bin/softapmanager` であることと、アダプターの接続を別々に確認します。起動しない場合は調査用に残りのファイルを保管してください。

```sh
sudo mv -n /etc/systemd/system/softapmanager.service.d/zz-sf6-boundsfix.conf /etc/systemd/system/softapmanager.service.d/zz-sf6-boundsfix.conf.disabled
sudo systemctl daemon-reload
sudo systemctl restart softapmanager
systemctl show softapmanager -p ActiveState -p ExecStart -p MainPID
pid=$(systemctl show softapmanager -p MainPID --value)
[ "$pid" -gt 0 ] && sudo readlink "/proc/$pid/exe"
```

GPT 作成の自動アンインストーラー（任意）はリポジトリ一式が必要です。削除前にファイルを照合します。

```sh
sudo bash scripts/uninstall.sh
```
