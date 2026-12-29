[English](installation.md) · [简体中文](installation.zh-CN.md) · [日本語](installation.ja.md) · [README](../README.ja.md)

# Steam Frame · 診断とインストール手順

> [!WARNING]
> **自動インストーラーとアンインストーラーは GPT が作成したもので、Steam Frame の実機ではまだテストしていません。使用には十分ご注意ください。**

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

**v0.1.1-beta**　手動版と自動版のファイルを統一しました。既存の起動前処理を残すため、空の `ExecStartPre=` を削除しました。新版は実機未検証です。自動版の更新は不要です。旧手動版を更新する場合は元のハッシュを確認し、本プロジェクトの 2 ファイルをサービス設定ディレクトリの外にバックアップしてから、下表の権限で両方を置き換えて再起動してください。元に戻すには両方のバックアップを復元して再起動します。

手動版 ZIP 内の 2 ファイルを展開してください。必要なディレクトリは root:root、0755 で作成してください。他の設定や元のプログラムは上書きしないでください。

| 本体の配置先 | 権限 |
| --- | --- |
| `/var/lib/sf6-exp/prepare-softapmanager-boundsfix.sh` | root:root · 0755 |
| `/etc/systemd/system/softapmanager.service.d/zz-sf6-boundsfix.conf` | root:root · 0644 |

配置後、本体を再起動します。準備スクリプトはサービス起動時に実行されます。ZIP に GPT 作成の自動インストーラーとアンインストーラーは含まれません。

## 自動インストール（任意）

本体上のリポジトリ直下で、内容を確認してから sudo を使用します。Bash、systemd、coreutils、flock、iw が必要です。元ファイルのハッシュを確認し、失敗時には復元を試みます。

```sh
sudo bash scripts/install.sh
```

## 動作確認

Steam の接続状態と wlanap の 6 GHz 動作を確認し、再起動後も確認してください。認証情報を含むログは共有しないでください。

## 削除

手動で削除するには、以下のコマンドで本プロジェクトの設定だけを無効にします。ExecStart が /usr/bin/softapmanager に戻ったことを確認してから関連ファイルを整理してください。自動復元に失敗した場合もこの手順を使用できます。

```sh
sudo mv -n /etc/systemd/system/softapmanager.service.d/zz-sf6-boundsfix.conf /etc/systemd/system/softapmanager.service.d/zz-sf6-boundsfix.conf.disabled
sudo systemctl daemon-reload
sudo systemctl restart softapmanager
systemctl show softapmanager -p ActiveState -p ExecStart
```

GPT 作成の自動アンインストーラー（任意）はリポジトリ一式が必要です。削除前にファイルを照合します。

```sh
sudo bash scripts/uninstall.sh
```
