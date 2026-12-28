#!/bin/bash
# 逐组输入；每组单独一个进程，互不影响
B="$(dirname "$0")/../out/e2e.app/Contents/MacOS/test_e2e"
perl -e 'alarm 100; exec @ARGV' "$B" "$@" 2>&1 | grep -E '=>|xception|rror|atal' 
