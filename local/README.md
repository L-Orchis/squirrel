# 自改版鼠须管

基于官方 `master`，合入 [rime/squirrel#1208](https://github.com/rime/squirrel/pull/1208)（展开选字），再加下面这些改动。

## 新选项

写在 `squirrel.custom.yaml` 的 `style` 或某个配色里，不写就和官方一样。

| 选项 | 作用 |
|---|---|
| `padding_x` / `padding_y` | 文字到外框的左右 / 上下距离，和圆角无关 |
| `hilited_margin` | 选中块到外框的距离，和圆角无关 |
| `grid_fit_collapsed` | 收起时宽度跟着候选词走，不固定为 `grid_width` |
| `grid_show_chevron` | 是否显示右侧小箭头 |
| `grid_row_dividers` | 是否显示行间横线 |

候选框高度 = 21（15 号字行高）+ 2 × `padding_y`。现在用的是 33，即 `padding_y: 6`。

官方最新的源码在 macOS 26 上换成了“液态玻璃”。加上 `grid_background_style: blur`，就还是 1.1.2 那种毛玻璃。

## 修正

- 收起时数字键先交给引擎，`R1234.5`、`cC1+2` 这类输入才能打出来。
- 选中第 1 个词时往下移，始终落在第 1 个；以前第一个词很长时会跳到第 2 个。
- 关掉了自动更新，否则官方更新会覆盖自改版。

## 用法

只支持 Apple 芯片。需要命令行工具，并且已装好官方版 1.1.2。

```bash
local/build.sh          # 编译打包
local/install.sh        # 安装，要开机密码；会先备份官方版
local/height.sh 33      # 换高度，不要密码
local/restore.sh        # 换回官方版
```

`install.sh` 和 `height.sh` 只改名为 `glass_light`、`glass_dark` 的配色。

## 测试

```bash
local/tests/run.sh unit                     # 自带用例
rsync -a --exclude sync --exclude LOCK ~/Library/Rime/ /tmp/rime-copy/
local/tests/run.sh e2e /tmp/rime-copy       # 真实引擎按键，用词库副本
local/tests/cases.sh 'haiyou{down}' 'R1234.5'
```

## 跟进官方更新

```bash
git fetch upstream && git merge upstream/master
```
