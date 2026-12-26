#!/usr/bin/env bash
# 用 mihomo 内核把 domain/ 与 ip/ 下的 yaml 规则集转换为 mrs。
# classical/process/geo 不支持 MRS（内核限制），跳过。
set -euo pipefail
MIHOMO="${MIHOMO:-mihomo}"
cd "$(dirname "$0")/.."
find domain -name '*.yaml' | while read -r f; do
  "$MIHOMO" convert-ruleset domain yaml "$f" "${f%.yaml}.mrs"
  echo "domain: $f"
done
find ip -name '*.yaml' | while read -r f; do
  "$MIHOMO" convert-ruleset ipcidr yaml "$f" "${f%.yaml}.mrs"
  echo "ipcidr: $f"
done
