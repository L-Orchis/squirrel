#!/usr/bin/env python3
"""给毛玻璃皮肤写入新选项。用法: set_height.py <squirrel.custom.yaml> <候选框高度，如 37/35/33>
官方版不认识这些选项，会直接忽略，所以还原官方版时不用改回来。"""
import re, sys
path, height = sys.argv[1], float(sys.argv[2])
pad = (height - 21) / 2                      # 21 = 15 号字的行高
if not 4 <= pad <= 14: sys.exit("高度请在 29 到 49 之间")
opts = {"padding_x": 11, "padding_y": f"{pad:g}", "hilited_margin": 3, "expandable_grid": "true", "grid_background_style": "blur",
        "grid_fit_collapsed": "true", "grid_show_chevron": "false", "grid_row_dividers": "false", "grid_width": 470}
out, inside, done = [], False, 0
for line in open(path, encoding="utf-8").read().split("\n"):
    if re.match(r'  "', line): inside = bool(re.match(r'  "preset_color_schemes/glass_(light|dark)":', line))
    if inside and re.match(r"    (%s):" % "|".join(opts), line): continue
    out.append(line)
    if inside and line.startswith("    border_height:"):
        out += [f"    {k}: {v}" for k, v in opts.items()]; done += 1
if done != 2: sys.exit(f"没找到两套毛玻璃配色（{done}），没有改动")
open(path, "w", encoding="utf-8").write("\n".join(out))
