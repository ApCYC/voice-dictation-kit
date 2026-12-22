# Offline Voice Dictation Kit (Linux)

離線多語種語音輸入工具（On/Off 快捷鍵切換），支援 **台灣繁體中文（自動 OpenCC 轉換）**、**巴西葡萄牙語** 與 **英語**。

## 特色
* **完全離線**：使用 `faster-whisper`，無須網路或雲端 API。
* **智慧硬體偵測**：
  * 有 **NVIDIA GPU** 時自動啟用 CUDA (`large-v3-turbo`, `float16`)。
  * 無獨顯（Intel / AMD APU 或純 CPU）時自動使用 `small` (`int8`)。
* **跨發行版支援**：支援 **Linux Mint / Ubuntu / Debian (`apt`)** 與 **CachyOS / Arch (`pacman`)**，自動偵測 **X11** 與 **Wayland**。

## 一鍵安裝
```bash
git clone <你的-repo-網址>
cd voice-dictation-kit
chmod +x install.sh
./install.sh
```

安裝完成後，到系統設定的「鍵盤快捷鍵」新增自訂指令：
`~/.local/bin/voice-dictate`
