# HoloCure 简体中文汉化补丁（一键安装）

适用游戏版本：**0.7.1746645739（2025/5/8 版本）**

这是一个给 Steam 版《HoloCure - Save the Fans!》使用的简体中文补丁。
安装后会替换游戏目录中的：

- `HoloCure.exe`
- `data.win`

安装脚本会自动备份原文件，可以随时还原。

---

## 说明

- 本补丁基于巴哈姆特作者 **云韾（yobettin）** 的完整繁体中文补丁制作。
- 简体文本由 OpenCC 自动转换；游戏原本使用的点阵字体只包含繁体/日文字形，直接转换会出现大量方框，因此补丁同时向 `jpFont` / `jpFont2` 注入了缺少的简体字形，并重新排序字形表。
- 因为文本是自动转换的，个别用语/名词可能不够口语化；但界面、角色、武器、道具、技能说明等主要内容均可正常显示。
- 补丁免费提供，请勿用于售卖或商业用途。
- 如果游戏更新，Steam 可能会覆盖补丁；需要等对应版本更新后再安装。

---

## Linux / Steam Deck 安装

```bash
cd HoloCure_简中汉化补丁
chmod +x install.sh uninstall.sh
./install.sh
```

脚本会自动查找 Steam 游戏目录。没有找到时手动指定：

```bash
./install.sh '/mnt/steam/SteamLibrary/steamapps/common/HoloCure'
```

启动游戏。如果界面不是中文，进入：

**Settings → Language → 中文**

安装脚本会尝试自动把语言设为中文；如果没有生效，手动选一次即可。

### 还原

```bash
./uninstall.sh
```

或在 Steam 中：
**右键 HoloCure → 属性 → 已安装文件 → 验证游戏文件完整性**

---

## Windows 安装

1. 解压整个文件夹（不要只复制 bat 文件，`patch` 文件夹必须和 bat 在一起）。
2. 双击 **`一键安装简体中文.bat`**（或 `install.bat`）。
3. 脚本会自动查找 Steam 游戏目录；没有找到时，可以把 HoloCure 文件夹拖进窗口，或手动输入路径，例如：
   `D:\SteamLibrary\steamapps\common\HoloCure`
4. 启动游戏，进入 **Settings → Language → 中文**。

脚本会自动备份原文件，并尝试把语言设置为中文。

### 还原

双击 **`一键还原简体中文.bat`**（或 `uninstall.bat`），或在 Steam 中验证游戏文件完整性。

---

## 备份位置

Linux 安装时会在游戏目录下创建：

```
HoloCure_简中补丁_备份_年月日_时分秒/
```

Windows 版备份文件夹名为 `HoloCure_CN_simp_backup_...`。

---

## 文件校验

原版（0.7.1746645739）：

- `HoloCure.exe` SHA-256：`8c9eb4c6042dfbe2e136fc9f96e3fcaddf9bdcf7cc6b59327ee9ac24fe315b36`
- `data.win` SHA-256：`0e40d7d70d835ff9786500c0d345da481fdac34aee6efd95142108ccc6d876c3`

简体补丁：

- `patch/HoloCure.exe` SHA-256：`22f870ff3e9ee6507bfe227c32c9eaf870b3cac0b7360314489b8fd31558232e`
- `patch/data.win` SHA-256：`f8860e9a629dbeb7ec154deedfe04590389f078428442834598c95c18a941fe0`

---

## 致谢

- 繁体中文文本与原始字体补丁：**云韾（yobettin）**
  <https://forum.gamer.com.tw/C.php?bsn=75215&snA=45>
- 简体转换、字形注入与安装脚本：本补丁整理制作。

如果更希望使用原作者的繁体版本，也可以使用同目录下的 `HoloCure_繁中汉化补丁`。
