# Dotfiles

macOS環境の設定ファイル一元管理リポジトリ

## 📁 構成

```
dotfiles/
├── .gitignore              # 認証情報・個人情報の除外設定
├── README.md               # このファイル
├── .bin/                   # 実行可能スクリプト
│   └── setup_mac.sh       # macOS完全セットアップスクリプト
├── .config/                # アプリケーション設定
│   ├── git/               # Git設定
│   │   ├── .gitconfig    # Git設定ファイル（個人情報なし）
│   │   ├── .gitconfig.local.template  # 個人情報設定テンプレート
│   │   └── ignore        # グローバルignoreファイル
│   ├── zsh/               # Zsh設定
│   │   ├── .zshrc        # メインZsh設定ファイル
│   │   ├── aliases/      # エイリアス設定（分類別）
│   │   │   ├── git.zsh
│   │   │   ├── shell.zsh
│   │   │   └── tools.zsh
│   │   └── tools/        # 外部ツール設定
│   │       ├── completion.zsh
│   │       ├── atcoder.zsh
│   │       ├── fzf.zsh
│   │       ├── zoxide.zsh
│   │       └── utils.zsh
│   ├── yabai/             # Yabai（ウィンドウマネージャー）
│   ├── skhd/              # Skhd（キーボードショートカット）
│   ├── nvim/              # Neovim
│   ├── wezterm/           # WezTerm（ターミナル）
│   └── claude/            # Claude Code設定
```

## 🔒 セキュリティ

以下の情報は**リポジトリに含まれません**：

- SSH秘密鍵
- APIトークン・認証情報
- 個人情報（名前・メールアドレス）
- 環境固有の機密情報

個人情報は `~/.gitconfig.local` など、ローカルファイルで管理します。

## 🚀 セットアップ方法

### macOS完全セットアップ

Homebrew、必須パッケージ、Dotfilesを一括でセットアップします。

```bash
# リポジトリをクローン
git clone git@github.com:seesaw-monster/dotfiles.git ~/dotfiles
cd ~/dotfiles

# macOS完全セットアップを実行
./.bin/setup_mac.sh
```

このスクリプトは以下を実行します：
1. Homebrewのインストール（未インストールの場合）
2. 必須パッケージのインストール（Git, Neovim, mise, zsh, yabai, skhd, wezterm等）
3. Dotfilesのシンボリックリンク作成
4. Yabai/Skhdサービスの起動

### インストール後の設定

1. **Git個人情報を設定**
   ```bash
   # ~/.config/git/.gitconfig.local を編集
   vim ~/.config/git/.gitconfig.local

   # YOUR_NAME と YOUR_EMAIL を実際の値に置き換える
   ```

2. **シェルを再起動**
   ```bash
   exec $SHELL
   ```

3. **YabaiとSkhdのアクセシビリティ権限を設定**
   - システム設定 > プライバシーとセキュリティ > アクセシビリティ
   - yabaiとskhdにチェックを入れる

## 📝 各設定の説明

### Git設定
- `.config/git/.gitconfig`: 共通のGit設定（エディタ、デフォルトブランチなど）
- `.config/git/.gitconfig.local.template`: 個人情報設定のテンプレート
- `.config/git/ignore`: グローバルで無視するファイルパターン
- `~/.config/git/.gitconfig.local`: 個人情報（名前・メールアドレス）※リポジトリに含まれない

### Zsh設定
- `.config/zsh/.zshrc`: メインのZsh設定ファイル
- `.config/zsh/aliases/`: エイリアス設定（機能別に分類）
  - `git.zsh`: Gitコマンドのエイリアス
  - `shell.zsh`: 基本的なシェルコマンドのエイリアス
  - `tools.zsh`: 各種ツールのエイリアス
- `.config/zsh/tools/`: 外部ツール・プラグインの設定
  - `completion.zsh`: コマンド補完設定
  - `fzf.zsh`: fuzzy finder設定
  - `zoxide.zsh`: zoxide設定
  - `atcoder.zsh`: AtCoder関連コマンド
  - `utils.zsh`: 汎用ユーティリティコマンド

### アプリケーション設定
すべて `~/.config/` にシンボリックリンクとして配置されます

## 🔄 既存環境への適用

インストールスクリプトは既存の設定ファイルを自動的にバックアップします：
- バックアップ先: `~/.dotfiles_backup_YYYYMMDD_HHMMSS/`

## 🛠 手動でのシンボリックリンク作成

必要に応じて手動でリンクを作成できます：

```bash
# Git設定
ln -sf ~/dotfiles/.config/git ~/.config/git
ln -sf ~/dotfiles/.config/git/.gitconfig ~/.gitconfig

# Zsh設定
ln -sf ~/dotfiles/.config/zsh ~/.config/zsh
ln -sf ~/dotfiles/.config/zsh/.zshrc ~/.zshrc

# Neovim
ln -sf ~/dotfiles/.config/nvim ~/.config/nvim

# WezTerm
ln -sf ~/dotfiles/.config/wezterm ~/.config/wezterm

# Yabai
ln -sf ~/dotfiles/.config/yabai ~/.config/yabai

# Skhd
ln -sf ~/dotfiles/.config/skhd ~/.config/skhd

# Claude Code
ln -sf ~/dotfiles/.config/claude ~/.config/claude
```

## ⚠️ 注意事項

### SSH設定について
SSH設定（`~/.ssh/config`）はホスト情報を含む可能性があるため、このリポジトリには含まれていません。
別途、個人で管理してください。

### 機密情報の取り扱い
- APIキーやトークンは絶対にコミットしない
- `.gitignore` を確認し、機密情報が除外されていることを確認
- コミット前に `git diff` で変更内容を確認

## 📚 更新方法

設定を変更した後：

```bash
cd ~/dotfiles
git add .
git commit -m "設定を更新"
git push
```

## 🔧 トラブルシューティング

### シンボリックリンクが機能しない場合

```bash
# リンクの確認
ls -la ~/ | grep "^l"
ls -la ~/.config/ | grep "^l"

# リンクの再作成
./install.sh
```

### バックアップを復元する場合

```bash
# バックアップディレクトリから復元
cp -r ~/.dotfiles_backup_YYYYMMDD_HHMMSS/* ~/
```

### Yabai/Skhdが動作しない場合

```bash
# サービスの状態確認
yabai --check-sa
skhd --check-sa

# サービスの再起動
yabai --restart-service
skhd --restart-service

# ログの確認
tail -f /tmp/yabai_$USER.out.log
tail -f /tmp/skhd_$USER.out.log
```

## 📄 ライセンス

個人使用のための設定ファイルです。
