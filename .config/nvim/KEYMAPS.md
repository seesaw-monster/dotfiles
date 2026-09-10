# Neovim カスタムキーマップ設定

## 概要
このドキュメントは Neovim 設定で定義されている全てのカスタムキーマップをまとめたものです。  
設定ファイルの読み込み順序に応じて、キーマップの競合と上書きについても記載しています。

## ⚠️ 重要：キーマップの競合

以下のキーは複数の設定ファイルで定義されており、**後から読み込まれた設定で上書き**されます：

### `<C-l>` の競合
- **base.lua:50** - `:nohlsearch<CR><C-l>` (検索ハイライト解除)
- **lsp.lua:61** - `cmp.mapping.confirm({ select = true })` (補完確定) **← 最終的に有効**

---

## 1. 基本設定 (base.lua)

### 検索関連
| キー | モード | 動作 | 説明 |
|------|---------|------|------|
| `<Esc><Esc>` | Normal | `:nohlsearch<CR>` | 検索ハイライト解除 |
| `<C-l>` | Normal | `:nohlsearch<CR><C-l>` | 検索ハイライト解除 + 画面再描画 ⚠️**LSPで上書き** |

### 端末関連
| キー | モード | 動作 | 説明 |
|------|---------|------|------|
| `<C-[>` | Terminal | `<C-\><C-n>` | 端末モードから Normal モードへ |
| `<C-w>` | Terminal | `<C-\><C-n>` | 端末モードから Normal モードへ |

### 矢印キー無効化
| キー | モード | 動作 | 説明 |
|------|---------|------|------|
| `<Up>` | Normal | `<Nop>` | 矢印キー無効化 |
| `<Down>` | Normal | `<Nop>` | 矢印キー無効化 |

---

## 2. 移動・編集 (keymaps.lua)

### スムーズ移動
| キー | モード | 動作 | 説明 |
|------|---------|------|------|
| `gj` | Normal | `gj` | 表示行下移動 |
| `gk` | Normal | `gk` | 表示行上移動 |
| `gl` | Normal | `l` | 右移動 |
| `gh` | Normal | `h` | 左移動 |
| `<leader>g` | Normal | `''` | 空のマッピング |

### 加速移動 (accelerated-jk)
| キー | モード | 動作 | 説明 |
|------|---------|------|------|
| `j` | Normal | `<Plug>(accelerated_jk_gj)` | 加速下移動 |
| `k` | Normal | `<Plug>(accelerated_jk_gk)` | 加速上移動 |

### 大文字変換
| キー | モード | 動作 | 説明 |
|------|---------|------|------|
| `<C-u>` | Insert | カーソル前の単語を大文字に変換 | 式マッピング |

### クリップボード
| キー | モード | 動作 | 説明 |
|------|---------|------|------|
| `<leader>y` | Normal/Visual | `"+y` | クリップボードへヤンク |
| `<leader>Y` | Normal | `"+Y` | 行をクリップボードへヤンク |
| `<leader>p` | Normal/Visual | `"+p` | クリップボードからペースト |
| `<leader>P` | Normal/Visual | `"+P` | クリップボードからペースト（前） |
| `<leader>cp` | Normal | カレントファイルの相対パスをクリップボードへコピー | `getcwd()`基準の相対パス（`expand('%:.')`）。無名バッファ時は警告のみ |

---

## 3. LSP関連 (lsp.lua)

### 定義・参照ジャンプ
| キー | モード | 動作 | 説明 |
|------|---------|------|------|
| `gD` | Normal | `vim.lsp.buf.declaration()` | 宣言へジャンプ |
| `gd` | Normal | `vim.lsp.buf.definition()` | 定義へジャンプ |
| `gi` | Normal | `vim.lsp.buf.implementation()` | 実装へジャンプ |
| `gr` | Normal | `vim.lsp.buf.references()` | 参照一覧表示 |
| `K` | Normal | `vim.lsp.buf.hover()` | ホバー情報表示 |

### ワークスペース操作
| キー | モード | 動作 | 説明 |
|------|---------|------|------|
| `<space>wa` | Normal | `vim.lsp.buf.add_workspace_folder()` | ワークスペースフォルダ追加 |
| `<space>wr` | Normal | `vim.lsp.buf.remove_workspace_folder()` | ワークスペースフォルダ削除 |
| `<space>wl` | Normal | ワークスペースフォルダ一覧表示 | デバッグ用 |

### コード操作
| キー | モード | 動作 | 説明 |
|------|---------|------|------|
| `<space>D` | Normal | `vim.lsp.buf.type_definition()` | 型定義へジャンプ |
| `<space>rn` | Normal | `vim.lsp.buf.rename()` | シンボル名変更 |
| `<space>ca` | Normal | `vim.lsp.buf.code_action()` | コードアクション実行 |
| `<space>f` | Normal | `vim.lsp.buf.formatting()` | コードフォーマット |

### 診断情報
| キー | モード | 動作 | 説明 |
|------|---------|------|------|
| `<space>e` | Normal | `vim.lsp.diagnostic.show_line_diagnostics()` | 行診断表示 |
| `[d` | Normal | `vim.lsp.diagnostic.goto_prev()` | 前の診断へ |
| `]d` | Normal | `vim.lsp.diagnostic.goto_next()` | 次の診断へ |
| `<space>q` | Normal | `vim.lsp.diagnostic.set_loclist()` | 診断一覧表示 |

### 補完 (nvim-cmp)
| キー | モード | 動作 | 説明 |
|------|---------|------|------|
| `<C-p>` | Insert | `cmp.mapping.select_prev_item()` | 前の候補選択 |
| `<C-n>` | Insert | `cmp.mapping.select_next_item()` | 次の候補選択 |
| `<C-l>` | Insert | `cmp.mapping.confirm({ select = true })` | 候補確定 ⚠️**base.luaを上書き** |
| `<C-k>` | Normal | `vim.lsp.buf.signature_help()` | シグネチャヘルプ |

---

## 4. デバッガー (debugger.lua)

### デバッグ実行制御
| キー | モード | 動作 | 説明 |
|------|---------|------|------|
| `<F5>` | Normal | `:DapContinue<CR>` | デバッグ開始/継続 |
| `<F10>` | Normal | `:DapStepOver<CR>` | ステップオーバー |
| `<F11>` | Normal | `:DapStepInto<CR>` | ステップイン |
| `<F12>` | Normal | `:DapStepOut<CR>` | ステップアウト |

### ブレークポイント操作
| キー | モード | 動作 | 説明 |
|------|---------|------|------|
| `<leader>b` | Normal | `:DapToggleBreakpoint<CR>` | ブレークポイント切り替え |
| `<leader>B` | Normal | 条件付きブレークポイント設定 | 条件入力あり |
| `<leader>lp` | Normal | ログポイント設定 | メッセージ入力あり |

### デバッグUI・その他
| キー | モード | 動作 | 説明 |
|------|---------|------|------|
| `<leader>d` | Normal | `:lua require("dapui").toggle()<CR>` | デバッグUI切り替え |
| `<leader>dr` | Normal | `:lua require("dap").repl.open()<CR>` | REPL開く |
| `<leader>dl` | Normal | `:lua require("dap").run_last()<CR>` | 最後のデバッグ実行 |

---

## 5. ファイラー (filer.lua)

### ファイルツリー操作
| キー | モード | 動作 | 説明 |
|------|---------|------|------|
| `<C-n>` | Normal | `:Fern . -reveal=% -drawer -toggle -width=30<CR>` | ファイルツリー表示切り替え |

---

## 6. バッファタブ (barbar.lua)

[barbar.nvim](https://github.com/romgrk/barbar.nvim) によるバッファのタブ表示。macOS ターミナルで化けやすい barbar デフォルトの Alt キーは使わず、`<Tab>`/`<S-Tab>` と `<leader>t` 系に統一。

⚠️ `<leader>b`（単体）は debugger.lua の `DapToggleBreakpoint` が既に使用しているため、barbar のプレフィックスは `<leader>b` ではなく `<leader>t` を採用（前方一致による入力待ちの衝突を回避）。

### バッファ切り替え
| キー | モード | 動作 | 説明 |
|------|---------|------|------|
| `<Tab>` | Normal | `:BufferNext<CR>` | 次バッファへ |
| `<S-Tab>` | Normal | `:BufferPrevious<CR>` | 前バッファへ |

### バッファ操作
| キー | モード | 動作 | 説明 |
|------|---------|------|------|
| `<leader>tp` | Normal | `:BufferPin<CR>` | ピン留めトグル |
| `<leader>tc` | Normal | `:BufferClose<CR>` | バッファを閉じる |
| `<leader>tj` | Normal | `:BufferPick<CR>` | ピックモードでジャンプ |
| `<leader>t<` | Normal | `:BufferMovePrevious<CR>` | タブを左へ移動 |
| `<leader>t>` | Normal | `:BufferMoveNext<CR>` | タブを右へ移動 |
| `<leader>1`〜`<leader>9` | Normal | `:BufferGoto {N}<CR>` | N番目のバッファへ |

---

## 8. 旧設定 (dein_lazy.toml)

### 補完関連 (無効化済み)
| キー | モード | 動作 | 説明 |
|------|---------|------|------|
| `<Tab>` | Insert | ddc補完 | 現在は無効 |
| `<S-Tab>` | Insert | ddc前候補選択 | 現在は無効 |

---

## 設定読み込み順序

1. **base.lua** - 基本設定
2. **lsp.lua** - LSP設定
3. **filer.lua** - ファイラー設定
4. **debugger.lua** - デバッガー設定
5. **keymaps.lua** - 追加キーマップ

**注意**: 後から読み込まれた設定が先の設定を上書きします。

---

## Leader キー

leader キーは `base.lua` で `<Space>` に変更されています（`vim.g.mapleader = ' '`）。

---

## 最終更新
このドキュメントは設定ファイルの解析に基づいて作成されました。  
設定変更時は本ドキュメントの更新も必要です。