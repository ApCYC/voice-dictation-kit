# Offline Voice Dictation Kit (Linux)

離線多語種語音輸入工具（On/Off 快捷鍵切換），支援 **台灣繁體中文（自動 OpenCC 轉換）**、**巴西葡萄牙語** 與 **英語**。

## 特色
* **完全離線**：使用 `faster-whisper`，無須網路或雲端 API。
* **智慧硬體偵測**：
  * 有 **NVIDIA GPU** 時自動啟用 CUDA（`large-v3-turbo`, `float16`）。
  * 無獨顯（Intel / AMD APU 或純 CPU）時自動使用 `small`（`int8`）。
* **跨發行版支援**：支援 **Linux Mint / Ubuntu / Debian (`apt`)** 與 **CachyOS / Arch (`pacman`)**，自動偵測 **X11** 與 **Wayland**。

---

## 一鍵安裝

```bash
git clone https://github.com/ApCYC/voice-dictation-kit.git
cd voice-dictation-kit
chmod +x install.sh
./install.sh
```

---

## 設定快捷鍵（各桌面環境 / 視窗管理器）

安裝完成後，請將快捷鍵指令設為：
`~/.local/bin/voice-dictate`（若桌面環境不支援 `~`，請填完整路徑，例如 `/home/你的使用者名稱/.local/bin/voice-dictate`）。

### 1. KDE Plasma
1. 開啟 **系統設定 (System Settings)** → **鍵盤 (Keyboard)** → **快捷鍵 (Shortcuts)**。
2. 點選右上角 **新增 (Add New)** → **指令 (Command or Script...)**。
3. 指令填入 `~/.local/bin/voice-dictate`，設定你順手的按鍵（例如 `F9` 或 `Ctrl+Alt+Numpad 3`）。

### 2. Linux Mint (Cinnamon)
1. 開啟 **系統設定 (System Settings)** → **鍵盤 (Keyboard)** → **快捷鍵 (Shortcuts)** 頁籤。
2. 左側選擇 **自訂快捷鍵 (Custom Shortcuts)** → 點選 **新增自訂快捷鍵 (Add custom shortcut)**。
3. 名稱填入 `Voice Dictation`，指令填入 `/home/你的使用者名稱/.local/bin/voice-dictate`，再綁定按鍵即可。

### 3. GNOME (Ubuntu / Fedora)
1. 開啟 **設定 (Settings)** → **鍵盤 (Keyboard)** → **檢視與自訂快捷鍵 (View and Customize Shortcuts)**。
2. 拉到最下方選擇 **自訂快捷鍵 (Custom Shortcuts)** → **新增快捷鍵 (+)**。
3. 指令填入 `/home/你的使用者名稱/.local/bin/voice-dictate`，設定按鍵即可。

### 4. XFCE
1. 開啟 **設定 (Settings)** → **鍵盤 (Keyboard)** → **應用程式快捷鍵 (Application Shortcuts)**。
2. 點選 **新增 (Add)**，指令填入 `/home/你的使用者名稱/.local/bin/voice-dictate`，按下想綁定的按鍵。

### 5. Hyprland / Sway / i3（WM 使用者）
* **Hyprland**（`~/.config/hypr/hyprland.conf`）：
  ```ini
  bind = SUPER, V, exec, ~/.local/bin/voice-dictate
  ```
* **Sway / i3**（`~/.config/sway/config` 或 `~/.config/i3/config`）：
  ```ini
  bindsym $mod+v exec ~/.local/bin/voice-dictate
  ```

---

## 使用方式

1. 將游標點在任何你想輸入文字的視窗（瀏覽器、終端機、通訊軟體、文件等）。
2. **按第一下快捷鍵**：開始錄音（桌面通知會顯示「語音輸入中...」）。
3. **講完後按第二下快捷鍵**：停止錄音並開始離線辨識。
4. 辨識完成後，文字會**自動複製到剪貼簿並貼上**到目前游標位置（若無自動貼上，直接按 `Ctrl + V` 即可）。

> **第一次使用提醒**：首次執行會自動從 Hugging Face 下載並快取離線模型（CPU 版 `small` 約 500 MB；GPU 版 `large-v3-turbo` 約 1.6 GB），之後即可完全離線秒速使用。

---

## 進階與排錯

* **筆電 Copilot 鍵綁定（選用）**：
  部分筆電的 Copilot 鍵在硬體層會送出 `Meta + Shift + F23`，可安裝 `keyd` 並在 `/etc/keyd/default.conf` 將 `leftmeta+leftshift+f23` 映射為單純的快捷鍵組合（例如 `C-A-kp3`）。
* **若辨識顯示「未偵測到語音」**：
  * 請確認系統麥克風音量是否過低（建議調至 `70% ~ 100%`）。
  * 可查看錯誤紀錄檔排查：`cat /tmp/voice-dictate.log`。
