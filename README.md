# mihomo-rules

个人存放、所有人都可以调用的 mihomo（Clash Meta）内核规则集仓库。按类型分类，每个可转换的规则集同时提供 `.yaml` 和 `.mrs` 两种格式。

## 重要说明：MRS 的限制

mihomo 内核的 MRS 二进制格式只支持 `domain` 和 `ipcidr` 两种 behavior。`classical` behavior（包含 `PROCESS-NAME`、`GEOSITE`、`GEOIP`、`DOMAIN-KEYWORD` 等规则）上游内核不支持转换为 MRS，强行用 `convert-ruleset classical ...` 会 panic。因此：

- `domain/`、`ip/` 下的规则集：`.yaml` + `.mrs` 双格式，内容一致。
- `classical/`、`process/`、`geo/` 下的规则集：`.yaml` + `.list`（text 格式），无 `.mrs`。这是内核限制，不是遗漏，请勿把改名的 yaml 当 mrs 用。

## 目录结构

```
mihomo-rules/
├── domain/          # behavior: domain（yaml + mrs）
│   ├── cn/  gfw/  proxy/  direct/  reject/  ads/  ai/  streaming/  social/
│   └── vivo/vivo-reject-domain.{yaml,mrs}
├── ip/              # behavior: ipcidr（yaml + mrs）
│   ├── private/  cn/  telegram/  reject/
├── geo/             # behavior: classical（yaml + list，需内核 geo 数据）
│   ├── geosite/  geoip/
├── process/         # behavior: classical（yaml + list）
│   └── vivo/vivo-reject-process.{yaml,list}
├── classical/       # behavior: classical（yaml + list）
│   ├── vivo/vivo-reject.{yaml,list}   # vivo/iQOO 全部拒绝规则
│   └── direct/  proxy/  reject/
├── scripts/         # 重新生成 mrs 的脚本
├── README.md
└── LICENSE          # MIT
```

标注“示例”的规则集只含少量条目，用于演示格式与引用方式，不是完整列表；`ip/private` 为真实可用的私有/保留地址段。需要完整列表时请替换为权威数据源并重新生成。

## vivo / iQOO 拒绝规则

用户提供的规则（18 条 `PROCESS-NAME` + 1 条 `DOMAIN-SUFFIX,vcode-od.vivo.com.cn`，策略均为拒绝连接）拆分如下，策略不在规则集内写死，由引用处的 `RULE-SET,...,REJECT` 指定：

- `classical/vivo/vivo-reject.yaml`：全部 19 条，classical 一份搞定。
- `process/vivo/vivo-reject-process.yaml`：仅 18 条 PROCESS-NAME。
- `domain/vivo/vivo-reject-domain.yaml` / `.mrs`：仅域名部分，可用 MRS。

## 使用方法（rule-providers 示例）

把 `kgsadness-beep/mihomo-rules` 换成本仓库地址。MRS 格式必须写 `format: mrs` 且 behavior 与文件类型一致。

```yaml
rule-providers:
  vivo-reject:
    type: http
    behavior: classical
    format: yaml
    url: "https://raw.githubusercontent.com/kgsadness-beep/mihomo-rules/main/classical/vivo/vivo-reject.yaml"
    path: ./ruleset/vivo-reject.yaml
    interval: 86400
  vivo-reject-domain:
    type: http
    behavior: domain
    format: mrs
    url: "https://raw.githubusercontent.com/kgsadness-beep/mihomo-rules/main/domain/vivo/vivo-reject-domain.mrs"
    path: ./ruleset/vivo-reject-domain.mrs
    interval: 86400
  cn-domain:
    type: http
    behavior: domain
    format: mrs
    url: "https://raw.githubusercontent.com/kgsadness-beep/mihomo-rules/main/domain/cn/cn.mrs"
    path: ./ruleset/cn.mrs
    interval: 86400
  private-ip:
    type: http
    behavior: ipcidr
    format: mrs
    url: "https://raw.githubusercontent.com/kgsadness-beep/mihomo-rules/main/ip/private/private.mrs"
    path: ./ruleset/private.mrs
    interval: 86400
  geosite-cn:
    type: http
    behavior: classical
    format: yaml
    url: "https://raw.githubusercontent.com/kgsadness-beep/mihomo-rules/main/geo/geosite/geosite-cn.yaml"
    path: ./ruleset/geosite-cn.yaml
    interval: 86400

rules:
  - RULE-SET,vivo-reject,REJECT
  - RULE-SET,private-ip,DIRECT,no-resolve
  - RULE-SET,cn-domain,DIRECT
  - RULE-SET,geosite-cn,DIRECT
  - MATCH,PROXY
```

注意：`PROCESS-NAME` 匹配需要客户端/内核能获取进程信息（如 TUN 模式或 Android 客户端），否则进程规则不会命中。`GEOSITE`/`GEOIP` 需要内核已下载 geosite/geoip 数据。

## 重新生成 MRS

```bash
# 下载 mihomo 内核后：
./mihomo convert-ruleset domain yaml domain/cn/cn.yaml domain/cn/cn.mrs
./mihomo convert-ruleset ipcidr yaml ip/private/private.yaml ip/private/private.mrs
# 或运行 scripts/build-mrs.sh（自动处理 domain/ 与 ip/ 下全部 yaml）
```

## 许可证

MIT License，见 [LICENSE](LICENSE)。任何人都可以自由使用、复制、修改和分发，保留版权声明即可。
