# SeqWire

[English](README.md) · [完整接口](pkg.generated.mbti) · [测试集说明](tests/README.md) · [MIT 许可](LICENSE)

SeqWire 是用纯 MoonBit 写的 JSON 记录流编解码库。日志导入时，一条记录写到一半就断了，读取器能报出错误字节、跳过坏记录、继续读下一条。把多行 JSON 转成单行后，还能把下游报错的位置映射回原始数据。库只依赖 MoonBit 核心包，由调用方提供字节，文件、网络和数据库由上层管理。

## 快速上手

安装新版 [MoonBit 工具链](https://www.moonbitlang.com/download/)，在项目根目录运行以下命令。JS 后端需要 Node.js，原生后端需要 C 工具链。

```sh
moon check
moon test
moon run cmd/recover
./verify.sh
```

[示例](cmd/recover/main.mbt)先收到半个大整数，下一块补齐了整数，又带来一个截断的数字和一条有效记录。终端应显示以下四行。

```text
accept {"id":9007199254740993}
id starts at input byte 11
reject byte 33: possible truncation: missing whitespace after scalar
accept {"ok":true}
```

在当前模块内新建可执行包时，在其 `moon.pkg` 导入 `import { "ledondev520/seqwire" }` 后可使用下面的完整主函数。每个输入源使用独立解码器，只有确认流已结束时才调 `finish`。

```moonbit
fn main {
  let r = @seqwire.Decoder::new(max_bytes=65536)
  let rows = r.feed(b"\x1e[1,")
  rows.append(r.feed(b"2]\n\x1e12\x1e{}\n"))
  rows.append(r.finish())
  for row in rows {
    match row.result {
      Ok(doc) => println(doc.text())
      Err(d) => println(d.describe())
    }
  }
}
```

程序依次输出 `[1,2]`、第 10 字节的截断提示和 `{}`。如果数据按行分隔，可选 `format=Ndjson` 或 `format=JsonLines`。

## 常用接口

| 调用 | 用途 |
| --- | --- |
| `validate(bytes)` | 校验一份 JSON，返回原文字节视图或诊断。数字不会经过浮点转换。 |
| `encode(bytes, format=Sequence)` | 先校验，再封装。无效输入不会生成半条输出。 |
| `decode(bytes)` | 收集全部记录，保留每条成功或失败的结果。 |
| `visit(bytes, callback)` | 顺序处理连续输入，借用原文字节，回调可抛错提前结束。 |
| `Decoder::new`、`feed`、`finish` | 分块解码。用 `position()` 看累计字节，`buffered()` 看暂存字节。 |
| `checkpoint()`、`restart()` | 从首条未处理记录的边界重新读取。 |
| `Document.raw`、`leading`、`text()` | 读取值的字节视图、跳过的前导空白长度、UTF-8 文本。 |
| `Document.encode`、`write_to` | 返回封装好的字节或写入复用缓冲区。可用 `compact=true` 压紧排版。 |
| `Frame.to_line()`、`MappedLine.original(i)` | 生成紧凑的 NDJSON 行，把行内字节下标换算成输入流的绝对位置。 |
| `Diagnostic.offset`、`reason`、`describe()` | 错误字节位置、可匹配的错误类型、不带原始内容的日志说明。 |

### 三种记录边界

| 模式 | 读取约定 | 写出约定 |
| --- | --- | --- |
| 默认 `Sequence` | ASCII RS（0x1e）开始一条记录，下一个 RS 或流结束时确认。忽略连续 RS，首个 RS 前的杂字节报错。 | RS、JSON、LF，默认保留内部排版。 |
| `Ndjson` | 必须以 LF 或 CRLF 结尾，禁止行中出现原始 CR。 | 紧凑 JSON 加 LF。 |
| `JsonLines` | 按 LF 切行，末行可省略 LF。允许合法的 JSON 空白。 | 紧凑 JSON 加 LF。 |

两种行模式都会报告空行。按 [RFC 7464 第 2.4 节](https://www.rfc-editor.org/rfc/rfc7464#section-2.4)，序列中顶层数字、`true`、`false`、`null` 后必须出现 JSON 空白。两个 RS 中间只有 `12` 时，原值可能是未写完的 `123`，应当拒绝。对象、数组和字符串能自行确定结尾，但同一条记录后面还有杂字节时仍会整条拒绝。

### 定位、续读和内存

- 输入偏移从 0 开始，用 Int64 表示字节数。记录范围为左闭右开区间 `[start, stop)`，不含 RS 或 LF。CRLF 的 CR 计入限额。缺失内容的错误可落在 `stop`。调用 `line.original(i)` 可定位输出字节，新增的 LF 或越界下标返回 `None`。编辑器提供 UTF-16 列号时，要先换算成 UTF-8 字节数。
- 处理完一次 `feed` 返回的所有结果后，再保存 `point = reader.checkpoint()`。重读时在同一份未改变的输入里定位到 `point.offset`，用 `point.restart()` 接收此处以后的字节。未完成的序列记录会从开头的 RS 重读。内存中的续读点只含参数和位置。持久化、数据源核对及写入事务由上层负责。重复调用 `finish` 返回空数组，再输入时按新流处理，累计偏移保留。
- 连续输入走借用视图，保留小片段可能连带保留整块源数据。长期保存时可用 `doc.raw.to_owned()` 单独复制。跨块记录会暂存并在完成时复制出来。映射后的行独立持有输出。处理异常时请保留诊断，库不会猜测或修补缺失字符。

## 实现和边界

[分帧器](stream.mbt)独立跟踪分隔符、累计位置和超限状态。[语法分析器](document.mbt)使用显式栈，[字节扫描器](lex.mbt)核对 UTF-8、转义、代理对与数字语法。[写出器](encode.mbt)按连续区段复制原文，[反向映射](mapping.mbt)按需记录每段起点。字符串中的空格、指数写法和重复键都能保留。业务方需要自行确定重复键是否可接受。

单条记录默认上限为 1,048,576 字节，包含空白。超限后清空暂存，跳到下一边界，在首个超出限额的字节上报错一次。非正字节限额拒绝非空记录。默认允许 256 层数组或对象，非正深度仅允许标量。单份校验和编码只限制嵌套深度。单块大小受 MoonBit 字节数组限制，流偏移必须在 Int64 范围内。拒绝 BOM、孤立代理项和非法 UTF-8。库不做 Unicode 归一化、模式校验或任意精度算术。

扫描时间为 O(n)，解析栈空间为 O(深度)。流式暂存空间为 O(单条字节上限)，另需计算返回结果占用。每次 `feed` 的结果数组随本次完成的记录数增长，长流应控制输入块大小。若紧凑输出有 k 段，映射占用 O(k)，查询为 O(log k)。连续数据无需复制载荷，记录、解析栈和结果仍需要分配内存。

## 测试和基准

在本地运行 `./verify.sh` 检查格式，并在 wasm-gc、js、native、wasm 上逐一编译、运行测试、比对示例输出。每次推送或提交拉取请求时，[GitHub Actions](.github/workflows/ci.yml) 会构建这四个后端，运行同一脚本，再用 `moon package --list` 列出将要打包的文件。

418 项测试由 100 项自编测试和 318 个独立 [JSONTestSuite 样本](tests/README.md)组成。样本中 95 个应接受，188 个应拒绝，35 个属于实现自选行为。分帧测试另覆盖 8 字节损坏流的全部 128 种切分、全部 256 种单字节扰动、深度、超限恢复、续读和来源定位。

运行 `moon bench --release --target native` 即可复测。下表是 Apple M6 arm64、MoonBit 1.0.0-rc3 上的一次结果，每批 1,024 条同构记录，共 55,296 字节。数据准备在计时区间之外。

| 内存操作 | 每批平均耗时 |
| --- | ---: |
| 逐条借用并累计原文长度 | 81.32 微秒 |
| 收集全部记录 | 82.42 微秒 |
| 每块输入 127 字节并累计原文长度 | 102.27 微秒 |

以上是单机微基准，不含存储、网络和后续业务开销。[基准源码](throughput_test.mbt)可供复核。

## 来源和许可

依据 [RFC 7464](https://www.rfc-editor.org/rfc/rfc7464)、[RFC 8259](https://www.rfc-editor.org/rfc/rfc8259)、[RFC 3629](https://www.rfc-editor.org/rfc/rfc3629)、[NDJSON](https://github.com/ndjson/ndjson-spec) 与 [JSON Lines](https://jsonlines.org/) 独立实现。AI 辅助了代码、测试和文档编写。代码采用 MIT 许可，第三方测试输入保留[单独的 MIT 许可声明](tests/LICENSE.JSONTestSuite)。
