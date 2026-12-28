# 自改版鼠须管

在官方[鼠须管](https://github.com/rime/squirrel)的基础上，加了**展开选字**，并让**高度和圆角可以分开调**。个人自用，不是官方版本。

平时是一行：

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="local/images/bar-dark.png">
  <img src="local/images/bar-light.png" alt="收起时的候选框" width="525">
</picture>

按 <kbd>↓</kbd> 或 <kbd>=</kbd> 展开：

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="local/images/grid-dark.png">
  <img src="local/images/grid-light.png" alt="展开后的候选框" width="525">
</picture>

## 和官方版有什么不同

| | 官方 1.1.2 | 这一版 |
|---|---|---|
| 更多候选词 | 一页一页翻 | 展开成多行，方向键移动，数字键选当前行 |
| 候选框高度 | 由圆角和边框决定，压低就得改圆角 | `padding_y` 单独调，圆角不动 |
| 选中块到边框的距离 | 由圆角和边框决定 | `hilited_margin` 单独调 |
| 自动更新 | 有 | 关闭，以免被官方版覆盖 |

另外修正了展开选字的两个问题：

- 收起时数字键会被候选框抢走，`R1234.5` 这类输入打不出来。
- 第一个候选词很长时，展开后会跳到下一行的第 2 个，而不是第 1 个。

### 毛玻璃

官方最新的源码在 macOS 26 上换成了苹果新出的“液态玻璃”，候选框的质感会和 1.1.2 不一样。想要 1.1.2 那种毛玻璃，在配色里加一行 `grid_background_style: blur`。`install.sh` 已经替你加好。

不写新选项时，候选框和官方源码画出来的一样。

## 安装

只支持 Apple 芯片。需要命令行工具，并且已装好官方版 1.1.2。

```bash
git clone -b local-glass https://github.com/L-Orchis/squirrel.git
cd squirrel
local/build.sh      # 编译，不需要 Xcode
local/install.sh    # 安装，会先备份官方版
local/restore.sh    # 换回官方版
```

`install.sh` 只会给名为 `glass_light`、`glass_dark` 的配色写入新选项。用别的配色，要自己在 `squirrel.custom.yaml` 里打开，然后重新部署：

```yaml
patch:
  "style/candidate_list_layout": linear   # 展开选字只支持横排
  "style/expandable_grid": true
  "style/padding_x": 11
  "style/padding_y": 6                    # 高度 = 字的行高 + 2 × padding_y
  "style/hilited_margin": 3
```

全部选项和测试方法见 [local/README.md](local/README.md)。

## 来源

展开选字来自 leocrayon 提交给官方的 [PR 1208](https://github.com/rime/squirrel/pull/1208)，官方尚未合入。其余改动见[提交记录](https://github.com/L-Orchis/squirrel/commits/local-glass)。授权条款与官方相同，为 GPL v3。

---

以下是官方原文。

    鼠鬚管
    爲物雖微情不淺
    新詩醉墨時一揮
    別後寄我無辭遠

    　　　——歐陽修

今由　[中州韻輸入法引擎／Rime Input Method Engine](https://rime.im)
及其他開源技術強力驅動

【鼠鬚管】輸入法
===
[![Download](https://img.shields.io/github/v/release/rime/squirrel)](https://github.com/rime/squirrel/releases/latest)
[![Build Status](https://github.com/rime/squirrel/actions/workflows/commit-ci.yml/badge.svg)](https://github.com/rime/squirrel/actions/workflows)
[![GitHub Tag](https://img.shields.io/github/tag/rime/squirrel.svg)](https://github.com/rime/squirrel)

式恕堂 版權所無

授權條款：[GPL v3](https://www.gnu.org/licenses/gpl-3.0.en.html)

項目主頁：[rime.im](https://rime.im)

您可能還需要 Rime 用於其他操作系統的發行版：

  * 【中州韻】（ibus-rime、fcitx-rime）用於 Linux
  * 【小狼毫】用於 Windows

安裝輸入法
---

本品適用於 macOS 13.0+

初次安裝，如果在部份應用程序中打不出字，請註銷並重新登錄。

使用輸入法
---

選取輸入法指示器菜單裏的【ㄓ】字樣圖標，開始用鼠鬚管寫字。
通過快捷鍵 `` Ctrl+` `` 或 `F4` 呼出方案選單、切換輸入方式。

定製輸入法
---

定製方法，請參考線上 [幫助文檔](https://rime.im/docs/)。

使用系統輸入法菜單：

  * 選中「在線文檔」可打開以上網址
  * 編輯用戶設定後，選擇「重新部署」以令修改生效

安裝輸入方案
---

使用 [/plum/](https://github.com/rime/plum) 配置管理器獲取更多輸入方案。

致謝
---

輸入方案設計：

  * 【朙月拼音】系列

    感謝 CC-CEDICT、Android 拼音、新酷音、opencc 等開源項目

程序設計：

  * 佛振
  * Linghua Zhang
  * Chongyu Zhu
  * 雪齋
  * faberii
  * Chun-wei Kuo
  * Junlu Cheng
  * Jak Wings
  * xiehuc

美術：

  * 圖標設計 佛振、梁海、雨過之後
  * 配色方案 Aben、Chongyu Zhu、skoj、Superoutman、佛振、梁海

本品引用了以下開源軟件：

  * Boost C++ Libraries  (Boost Software License)
  * capnproto (MIT License)
  * darts-clone  (New BSD License)
  * google-glog  (New BSD License)
  * Google Test  (New BSD License)
  * LevelDB  (New BSD License)
  * librime  (New BSD License)
  * OpenCC / 開放中文轉換  (Apache License 2.0)
  * plum / 東風破 (GNU Lesser General Public License 3.0)
  * Sparkle  (MIT License)
  * UTF8-CPP  (Boost Software License)
  * yaml-cpp  (MIT License)

感謝王公子捐贈開發用機。

問題與反饋
---

發現程序有 BUG，或建議，或感想，請反饋到 [Rime 代碼之家討論區](https://github.com/rime/home/discussions)

聯繫方式
---

技術交流，歡迎光臨 [Rime 代碼之家](https://github.com/rime/home)，
或致信 Rime 開發者 <rimeime@gmail.com>。

謝謝
