# agent-rules

[![License: CC BY 4.0](https://img.shields.io/badge/License-CC%20BY%204.0-lightgrey.svg)](../LICENSE)

**简体中文** | [English](#english)

写给 AI 编码代理的行为约束，集中在单个 [AGENTS.md](../AGENTS.md)（英文版：[AGENTS.en.md](../AGENTS.en.md)）。**为 [ZCode](https://zcode.z.ai/) 而写，按 Linux 桌面调校。**

一句话原则：**每条规则都是真约束，宁缺毋滥；验证与询问的强度与影响面成正比。**

## 哪些部分是平台特定的

其余内容与代理、操作系统无关，下面几处例外：

- **ZCode**——原则 1 围绕 ZCode 的提问工具（`AskUserQuestion`）写成，包含「写在 ASK 之前的正文会被折叠、等于没交付」这个坑。换一个提问机制不同的代理，这条需要重写。配图选择的渲染事实（对话内 mermaid 与本地绝对路径图片直接渲染）也是 ZCode 桌面客户端实测，换代理先验证。
- **Linux 桌面**——`本机操作约定（Linux）` 整节：用 `pkexec` 提权、批处理产物放 `/tmp/<task>/`，以及更安全的杀进程约定。macOS 或 Windows 上请删除或重写。
- **作者本机工具**——本机节里的 jev、Sayline 与 Motrix 是作者环境的示例，不是硬性要求；移植时替换成你自己的等价物。

## 内容

五节，十七条协作原则。完整条目见 [AGENTS.md](../AGENTS.md)。

**协作原则**

1. **决策分层与待决先问**——涉及架构、成本、数据安全、不可逆操作、与既有偏好相悖，或出现「下一步取决于用户选择」的分支时，先用提问工具拍板，拿到答复再输出最终内容。
2. **输入纪律**——对外的事实断言先取证，改动本机状态前先扫描，外来输入先核实再落实。
3. **本地 fork 优先**——遇到实现、行为或设计问题，有本地 fork 仓库就直接读其源码取证，不凭记忆或二手资料推断。
4. **公开构建反挖**——public build/lite 或裁剪仓库，先从 git 历史还原被删内容：定位裁剪提交、取父版本、分清可还原与从未入库。
5. **审计与修改分离**——审查类任务先交只读报告，获授权再动手。
6. **偏好操作而非建议**——环境搭建、系统配置、批量任务直接执行并交付；默认动作是执行而非请示。
7. **最小化与复用**——工具按需安装且每件能说出用途；写新东西前先查既有资产与现成方案。
8. **同一问题同类失败 ≥3 次就换方案**——不做第四次微修；换方案前先报告已试过的失败路径。
9. **故障处置**——出故障就停手，如实报告现状、影响面与回滚路径；能安全回滚的先回滚。
10. **指令歧义先复述确认**——歧义会改变对象、范围或破坏面时，动手前复述「对象＋范围＋口径」请用户确认；其余取最合理口径，开工时声明所取口径；做错即完整复述确认与完整回滚。
11. **长任务近上下文上限先落状态文件**——长任务把进度、判据与下一步写进项目内状态文件，再续跑或交接；状态文件只记进度与判据，不扩写成资料堆。
12. **任务收尾先核产物**——子代理或后台任务结束先核产物非空、完成标记与真实退出码。
13. **交付以优秀为下限**——先确定该领域优秀解并按优秀解执行，不按及格线交付。
14. **意图推断先于执行**——先推断真实目标与使用场景再选路径；要扩大范围或影响破坏面时先复述确认。
15. **专业质疑义务**——对用户的前提、范围与假设做专业审查；含糊、矛盾或不可行处直接指出并给替代方案。
16. **结构化转译**——把模糊需求转成目标、范围、判据、选项与风险的结构化表述，供用户拍板。
17. **降级仍须满足需求**——降级仍须满足需求；达不到就报与优秀解的差距及原因，交用户拍板，不静默出打折扣的结果。

**工作偏好**

- **语言与文风**：中文对话；对外产物用英文，惜字如金。
- **写作**：面向人的说明按 ASD-STE100；转述守原口径与条件边界；引用必须真实搜查。
- **呈现**：配图选择、Excalidraw 白板、结论先行；分隔用留白与层级。
- **专业语域**：口语输入先映射为专业概念与规范术语；结论用领域术语与规范句法表述，不照录口语原话。
- **交付**：本地成果给入口；汇报围绕价值；交付物只写已交付的价值；内部内容用 git 边界隔离；文档按所有权分层。
- **工程判据**：变更前定判据；架构约束构建期固化；操作交付含命令与验收；仅在复用场景明确时做通用化；方案先给完整终态；长探测分段回报。
- **版式与交付**：最终渲染器为准；支撑材料只认既定基准；改写前锁定下限；版式层级按用户给定；合稿先合并重复；docx 公式用 mathtext 预渲染。

**工具纪律**

- **写入与读取**：写入走 Write/Edit；Bash 只用于读与运行；编辑既有文件前先 Read。
- **仓库与版本**：自建件建仓；适配即自建；分支配名。
- **故障与数据**：退避重试、只读查询、第三方旁路、定期对账、写入异常停手、配置键稳定、删除标记先验差集。
- **浏览器与平台**：配置优先内置浏览器；平台拦截先核产物再重派；迁移后全量扫改引用。
- **质量闸**：转写质量闸（任意高频重复行）；长文整写后验尾；数值先验有效；工具链修源头；下载落地即验；Skill 沾边就调。
- **派生与任务**：派生值从源头生成；长任务后台化；子进程用显式 argv；对接 SDK 先核 peerDependencies。
- **暴露审计**：按声明性/行为性/结构性/指纹性/时序性/残留性六类逐面评估可推断信息与归因粒度；源码与制品同查。

**本机操作约定（Linux）**

- **下载与本地栈**：Motrix 下载；本地 jev 判断栈；Sayline ASR。
- **提权与进程**：`pkexec` 提权与免密范围；`pgrep` 核对后 `kill`；后台任务监控用有界轮询。
- **临时文件与备份**：`/tmp/<task>/` 暂存；删除/整理前全层扫描；备份新鲜度巡检。
- **门禁与拦截**：pre-push 门禁；安全钩子分诊；扫描无结论登记；误报拆单；被拦后改走合法设计；提交门禁跑到 clear。
- **桌面与网络**：运行中配置防写回；设备配置先快照；测试前备份共享状态并还原；dev 实例隔离；flatpak、Clash、数据库字段、供应商参数、402、日志采样、X 工具、venv。

**边界**

- **隐私与数据主权**：外发先说明去向；凭据留在磁盘上；shell 只输出键名或哈希；对外内容先过滤隐私字段。
- **发布边界**：线上故障只读取证；署名以用户指定为准；公开仓库用 noreply 邮箱；分享产物只写探测过的环境表述。

## 用法

1. 把 `AGENTS.md` 复制成你的全局指令文件（如 `~/.zcode/AGENTS.md` 或 `~/.claude/CLAUDE.md`），或放进某个项目根目录——项目级优先。
2. 「本机操作约定」与「边界」两节含作者本机的条目（提权方式、临时路径、Motrix、jev、Sayline）。移植时替换成你自己的实况；涉及具体机器的表述写成「先探测、缺失时降级」。
3. 规则贵精不贵多——留不下的规则只会稀释真正重要的那些。

## 配套工具

规则正文依赖下面这些东西。前两项是公开项目，链接直接给官方来源；第三项是 Linux 提权，脚本随本仓库一起提供。

- **ZCode**——规则就是为它写的，原则 1 依赖它的提问工具。官网 <https://zcode.z.ai/>，源码 <https://github.com/zai-org/ZCode>。
- **Motrix**——「下载统一走 Motrix」那节的工具本体，一个跨平台下载器。官网 <https://motrix.app/>，源码 <https://github.com/agalwood/Motrix>。规则里的 Motrix 操作用它自己的 CLI 或接口。
- **polkit 免密提权**——`pkexec` 默认每次都弹密码，无人值守的脚本会卡死在那里。本仓库带一个脚本，把 polkit 的**通用 action** 授权给指定组，让 `pkexec bash -c '...'` 免密可用：[`companion/polkit-nopasswd.sh`](../companion/polkit-nopasswd.sh)。先用 `--dry-run` 看它打算写什么，`--uninstall` 撤回。polkit 自身文档见 <https://polkit.pages.freedesktop.org/polkit/>。

⚠️ 那个 pkexec 脚本等于让指定组的成员**免密拿到 root**。这正是它的用途，也正是它的风险——只在确实需要无人值守 root 的机器上用，并且把那个组保持得尽量小。

## 相关

同一问题上的其它做法，可供对比：

- [agentsmd/agents.md](https://github.com/agentsmd/agents.md)——本文件遵循的 AGENTS.md 开放格式。
- [steipete/agent-rules](https://github.com/steipete/agent-rules)——一个体量大得多的个人规则集。
- [ciembor/agent-rules-books](https://github.com/ciembor/agent-rules-books)——从经典工程书里提炼出的规则。

## 许可

© 2026 climashscape，采用 [CC BY 4.0](../LICENSE) 许可——自由使用、修改与再分发，保留署名即可。

## English

My coding-agent collaboration rules, kept in a single [AGENTS.md](../AGENTS.md) (English version: [AGENTS.en.md](../AGENTS.en.md)) — behavioral constraints for AI coding agents, **written for [ZCode](https://zcode.z.ai/) and tuned to a Linux desktop**.

The idea in one line: **every rule is a real constraint, so keep them few — verification and questions scale with the blast radius of the action.**

### What is platform-specific

Everything else is agent- and OS-agnostic; these parts are not:

- **ZCode** — principle 1 is built around ZCode's asking tool (`AskUserQuestion`), including the trap that text written before the question gets collapsed and never read. Retarget it if your agent asks differently. The diagram rules also assume ZCode's desktop client, which renders Mermaid blocks and local absolute-path images inline — verify before porting.
- **Linux desktop** — the `本机操作约定（Linux）` section: `pkexec` for root commands, batch artifacts under `/tmp/<task>/`, and a safer process-killing convention. Drop or rewrite it on macOS or Windows.
- **Author-local tools** — the local section also names jev, Sayline and Motrix; they are examples from the author's setup, not requirements. Replace them with your own equivalents.

### Contents

Five sections, seventeen collaboration principles. Full rules: [AGENTS.md](../AGENTS.md).

**协作原则 — Collaboration principles**

1. **Decision tiers, ask first** — architecture, cost, data safety, irreversible actions, or any branch whose next step depends on the user: ask before delivering, not after.
2. **Input discipline** — search before asserting outside facts, scan before touching machine state, verify third-party input instead of accepting it wholesale.
3. **Prefer the local fork** — when a fork exists locally, read its source for evidence instead of inferring from memory or secondhand notes.
4. **Recover what trimmed public builds removed** — locate the trimming commit, read the parent version, and separate what can be restored from what never existed.
5. **Audit and modification are separate** — reviews land as read-only reports; act only once authorized.
6. **Act, don't advise** — set up the environment, run the batch, deliver the result. Asking is for decisions, not for permission to work.
7. **Minimize and reuse** — install tools on demand and be able to justify each one; check existing assets before writing anything new.
8. **Three same-class failures → change the approach** — not a fourth micro-fix; report the failed paths first.
9. **Incident handling** — stop, report state / blast radius / rollback path honestly, roll back when that is safe.
10. **Paraphrase ambiguous instructions first** — when the ambiguity changes the object, scope or blast radius, restate "object + scope + criteria" and get confirmation before acting; otherwise take the most reasonable reading and state it up front; if it turns out wrong, restate in full and roll back completely.
11. **Write a state file before nearing the context limit** — for long tasks, record progress, acceptance criteria and the next step in a project-local state file before continuing or handing off; the state file holds progress and criteria only, and never grows into a document pile.
12. **Verify outputs before closing a task** — when a subagent or background job ends, check that its output is non-empty, its completion marker is set and its exit code is real.
13. **Excellent is the floor for deliverables** — find the best solution in the field and execute to it, not to a passing grade.
14. **Infer intent before executing** — work out the real goal and use case first, then pick the path; confirm by restating before widening scope or blast radius.
15. **Duty to challenge professionally** — review the user's premises, scope and assumptions; name anything vague, contradictory or infeasible and offer an alternative.
16. **Structured translation** — turn fuzzy requests into goals, scope, criteria, options and risks the user can decide on.
17. **Never settle for a degraded result** — a fallback must still meet the need; if it cannot, report the gap to the best solution and let the user decide.

**工作偏好 — Work preferences**

- **Language and style**: Chinese dialogue; English for outward-facing artifacts, terse.
- **Writing**: human-facing prose per ASD-STE100; paraphrase within the original scope; cite only what you actually searched.
- **Presentation**: diagram selection, Excalidraw whiteboard, conclusion first; separate with whitespace and hierarchy.
- **Delivery**: local results get an entry point; report around value; deliverables state only delivered value; separate internal content with git boundaries; layer documentation by ownership.
- **Engineering criteria**: define acceptance criteria before change; enforce architecture constraints at build time; operation deliverables include commands and acceptance; design for reuse only when concrete; show the full end state; report long probes in segments.

**工具纪律 — Tool discipline**

- **Writing and reading**: all file writes through Write/Edit; Bash reads and runs only; Read before editing.
- **Repositories and versions**: self-built artifacts get a repo; adapting means self-building; branch naming.
- **Faults and data**: back off and retry; read-only queries; rollback-friendly third-party patches; periodic reconciliation; stop on write anomalies; stable config keys; verify set-difference semantics before deletion marks.
- **Browser and platform**: prefer the built-in browser for configuration; confirm the artifact before re-dispatching a filtered generation; sweep references after moves.
- **Quality gates**: transcription quality gate; write long documents whole, then verify the tail; validate numbers first; fix toolchains at the source; verify downloads; invoke a Skill whenever the task touches its scope.

**本机操作约定（Linux）— Local machine conventions**

- **Downloads and local stack**: Motrix; local jev judgment stack; Sayline ASR.
- **Privilege and processes**: `pkexec` and passwordless scope; confirm PID with `pgrep` before `kill`; monitor background jobs with bounded polling.
- **Temp files and backups**: `/tmp/<task>/`; scan every layer before deleting or reorganising; backup freshness checks.
- **Gates and blocks**: pre-push gate; triage security-hook blocks; log scans with no conclusion; split false positives; when blocked, switch to a legitimate design; run commit gates to an explicit clear.
- **Desktop and network**: guard against in-memory write-back; snapshot device configs; back up and restore shared state around tests; isolate dev instances; flatpak, Clash, database fields, provider parameters, 402, log sampling, X tools, venv.

**边界 — Boundaries**

- **Privacy and data sovereignty**: explain data flows before sending; credentials stay on disk; shell outputs key names or hashes only; filter personal fields before generating outward content.
- **Publishing**: diagnose live incidents read-only; signatures follow the user; noreply email for public commits; shareable artifacts state only probed environment facts.

### Usage

1. Copy `AGENTS.md` to your global instruction file (e.g. `~/.zcode/AGENTS.md` or `~/.claude/CLAUDE.md`), or into a project root — project-level rules win.
2. The local-machine and boundary sections carry author-specific items (privilege escalation, temp paths, Motrix, jev, Sayline). Replace them with your own reality; where a statement is machine-specific, write it as "probe first, degrade if missing".
3. Rules you won't enforce dilute the ones you will. Cut them.

### Companion tools

The rules lean on these. The first two are public projects — links go to the official sources; the third is a Linux privilege-escalation setup, and the script ships with this repository.

- **ZCode** — the agent these rules were written for; principle 1 relies on its asking tool. Site <https://zcode.z.ai/>, source <https://github.com/zai-org/ZCode>.
- **Motrix** — the cross-platform download manager behind the "downloads go through Motrix" convention. Site <https://motrix.app/>, source <https://github.com/agalwood/Motrix>. Use Motrix's own CLI or API.
- **Passwordless pkexec** — `pkexec` asks for a password every time, which stalls unattended scripts. This repository ships a script that grants polkit's **generic action** to a group, so `pkexec bash -c '...'` works unattended: [`companion/polkit-nopasswd.sh`](../companion/polkit-nopasswd.sh). Run it with `--dry-run` first to see what it would write, and `--uninstall` to revoke. Polkit's own documentation: <https://polkit.pages.freedesktop.org/polkit/>.

⚠️ The pkexec script gives every member of the chosen group passwordless root. That is the point, and the risk — use it only where unattended root is genuinely required, and keep that group small.

### Related

Other takes on the same problem, if you want something different:

- [agentsmd/agents.md](https://github.com/agentsmd/agents.md) — the open AGENTS.md format this file follows.
- [steipete/agent-rules](https://github.com/steipete/agent-rules) — a much larger personal ruleset.
- [ciembor/agent-rules-books](https://github.com/ciembor/agent-rules-books) — rules distilled from classic engineering books.

### Scenario rules

Eighteen rules that only apply in a specific scenario moved out of AGENTS.md on 2026-12-05 and are kept unchanged in [scenario-rules.md](scenario-rules.md) (English: [scenario-rules.en.md](scenario-rules.en.md)): diagram and layout choices, drafting and rewriting, the jev, Clash, flatpak and X diagnostics stack, and gate exception handling.

### License

© 2026 climashscape. Licensed under [CC BY 4.0](../LICENSE) — reuse, modify and redistribute freely; keep the attribution.
