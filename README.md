# CCASAP — Chinese Conversion as Soon as Possible

[中文](#中文) · [English](#english)

## 中文

Windows 上的簡繁轉換工具。選取文字，按快速鍵即可原地替換。

### 安裝

1. 用 WinGet 安裝 AutoHotkey v2 和 OpenCC。

   ```powershell
   winget install --id AutoHotkey.AutoHotkey -e
   winget install --id BYVoid.OpenCC -e
   ```

2. 下載並執行 [CCASAP.ahk](CCASAP.ahk)。

CCASAP 腳本負責處理快速鍵和呼叫 OpenCC。WinGet 負責安裝與更新依賴，執行檔、DLL 和字典由各自的套件提供。

### 使用方式

在可編輯欄位選取文字後，按下對應的快速鍵。

| 快速鍵 | 轉換 | 範例 |
| --- | --- | --- |
| `Ctrl+Alt+S` | 繁體 → 簡體 | 頭髮 → 头发 |
| `Ctrl+Alt+T` | 簡體 → 臺灣正體，含臺灣常用詞彙 | 数据库 → 資料庫 |

轉換結果以純文字貼回，並留在剪貼簿。CCASAP 使用應用程式的一般複製與貼上操作。

### 授權與致謝

本專案以 [WTFPL v2](LICENSE) 釋出，由 ChatGPT 協助撰寫。

## English

A Windows tool for converting between Traditional and Simplified Chinese. Select text and press a hotkey to replace it in place.

### Installation

1. Install AutoHotkey v2 and OpenCC with WinGet.

   ```powershell
   winget install --id AutoHotkey.AutoHotkey -e
   winget install --id BYVoid.OpenCC -e
   ```

2. Download and run [CCASAP.ahk](CCASAP.ahk).

The CCASAP script handles hotkeys and calls OpenCC. WinGet installs and updates the dependencies, and their respective packages provide the executables, DLLs, and dictionaries.

### Usage

Select text in an editable field and press the corresponding hotkey.

| Hotkey | Conversion | Example |
| --- | --- | --- |
| `Ctrl+Alt+S` | Traditional → Simplified | 頭髮 → 头发 |
| `Ctrl+Alt+T` | Simplified → Traditional Chinese as used in Taiwan, including local vocabulary | 数据库 → 資料庫 |

CCASAP pastes the result as plain text and leaves it on the clipboard. It uses the application's standard copy and paste operations.

### License and credits

Released under the [WTFPL v2](LICENSE). Written with assistance from ChatGPT.
