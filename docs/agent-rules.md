# agent-rules

[![License: CC BY 4.0](https://img.shields.io/badge/License-CC%20BY%204.0-lightgrey.svg)](../LICENSE)

**简体中文** | [English](#english)

写给 AI 编码代理的行为约束。常驻规则在 [AGENTS.md](../AGENTS.md)（英文版：[AGENTS.en.md](../AGENTS.en.md)）；18 条只在特定场景触发的规则在 [scenario-rules.md](scenario-rules.md)（英文版：[scenario-rules.en.md](scenario-rules.en.md)）。**为 [ZCode](https://zcode.z.ai/) 而写，按 Linux 桌面调校。**

一句话原则：**每条规则都是真约束，宁缺毋滥；验证与询问的强度与影响面成正比。**

## 哪些部分是平台特定的

其余内容与代理、操作系统无关，下面几处例外：

- **ZCode**——原则 1 围绕 ZCode 的提问工具（`AskUserQuestion`）写成，包含「写在 ASK 之前的正文会被折叠、等于没交付」这个坑。换一个提问机制不同的代理，这条需要重写。
- **Linux 桌面**——`本机操作约定（Linux）` 整节：用 `pkexec` 提权、批处理产物放 `/tmp/<task>/`，以及更安全的杀进程约定。macOS 或 Windows 上请删除或重写。
- **作者本机工具**——本机节里的 Sayline 与 Motrix 是作者环境的示例，不是硬性要求；`jev` 在场景规则里，同样只是示例。移植时替换成你自己的等价物。
- **许可分层**——规则与文档采用 CC BY 4.0；`companion/` 下的软件代码采用 MIT。复用脚本时按 MIT 处理，复用规则正文时按 CC BY 4.0 保留署名。

## 内容

常驻规则五节，十七条协作原则；完整条目见 [AGENTS.md](../AGENTS.md)。只在特定场景触发的 18 条规则见 [scenario-rules.md](scenario-rules.md)。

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
- **句法**：一句话只说一件事；用主动句；同一事物从头到尾同一称呼；一段不超过 6 句；步骤用编号列表；事实、推断、建议分开表述；不为简短省略必要的条件与例外。
- **专业语域**：口语输入先映射为专业概念与规范术语；结论用领域术语与规范句法表述，不照录口语原话。
- **转述按原口径与条件边界**：引号内原话逐字；转述不加严也不放宽；推断标注来源与不确定性，不署成原作者的话。
- **引用必须真实搜查**：写引用前实际检索，核对来源存在、可访问、支持论点且具领域权威；不相关或撑不住就不写，不凭记忆编造。
- **最终输出先结论后细节**：结论在前，细节在后；排版随内容复杂度伸缩。
- **本地成果主动给入口**：本地文件直接在回复里给绝对路径 Markdown 链接，不主动开窗口、不等用户索要。
- **汇报围绕价值**：围绕真正成立的价值组织，只保留支撑主线的材料；主张不超出证据，诚实披露不确定性。
- **公开仓只放使用者必需品**：提交、推送、建公开仓与写 README／注释／CHANGELOG／提交信息前按白名单判断；白名单只有使用说明、许可、源码、打包必需文件，开发文档与协作说明留在本机；已公开内容要重写历史才算收回。
- **文档按所有权分层**：每类事实只留一个 owner 文档，写当前契约与判据；过程留在 git 与状态文件。
- **变更前定判据**：动手前先定义验收判据；判据不明先补设计；优先可完整验证的路径。
- **架构约束构建期固化**：依赖方向、模块所有权、测试注册等约束写成构建期检查，不靠 review 记忆。
- **操作交付含命令与验收**：涉及操作时给可复制命令 + 验收标准；影响面大加已知坑与回滚预案；未实跑的命令明确标注。
- **产物面向未来设计**：仅在复用场景明确时做通用化、工具化，产出可复用代码。
- **方案先给完整终态**：先展示完整终态与建成它需要什么；分期只作落地路径，不稀释目标。
- **分隔用留白与层级**：默认禁用分隔横线；例外须专门设计（粗细、颜色、长短经审美决定，不是渲染器默认样式）、符合构图、确有必要；日常分隔靠空行、标题、列表与布局。
- **史实矛盾逐点裁定**：多源矛盾逐点裁定，一手文献优先；裁不了的明列未决。
- **长探测分段回报**：长探测与阻塞任务每完成一段就回报中间发现与已试路径。

**工具纪律**

- **写入与读取**：写入走 Write/Edit；Bash 只用于读与运行；编辑既有文件前先 Read。该约束针对 agent 对仓库内容的编辑；交付的安装器在用户机器上运行时写系统配置，不在此列。
- **故障与数据**：退避重试、只读查询、第三方旁路、定期对账、写入异常停手、配置键稳定。
- **浏览器与平台**：配置优先内置浏览器；平台拦截先核产物再重派；迁移后全量扫改引用。
- **质量闸**：转写质量闸（任意高频重复行）；长文整写后验尾；数值先验有效；工具链修源头；下载落地即验；Skill 沾边就调。
- **任务与依赖**：长任务后台化；子进程用显式 argv；对接 SDK 先核 peerDependencies。
- **暴露审计**：按声明性/行为性/结构性/指纹性/时序性/残留性六类逐面评估可推断信息与归因粒度；源码与制品同查。

**本机操作约定（Linux）**

- **下载与本地栈**：Motrix 下载；Sayline ASR。
- **提权与进程**：`pkexec` 提权与免密范围；`pgrep` 核对后 `kill`；后台任务监控用有界轮询。
- **临时文件与备份**：`/tmp/<task>/` 暂存；删除/整理前全层扫描；备份新鲜度巡检。
- **门禁与拦截**：pre-push 门禁；安全钩子分诊；误报拆单；被拦后改走合法设计；提交门禁照常通过。
- **桌面与网络**：运行中配置防写回；设备配置先快照；测试避开共享状态；dev 实例隔离；数据库字段、供应商参数、402、日志采样、venv。

**边界**

- **隐私与数据主权**：外发先说明去向；凭据隔离在上下文之外；shell 只输出键名或哈希；对外内容先过滤隐私字段。
- **发布边界**：线上故障只读取证；署名以用户指定为准；公开仓库用 noreply 邮箱；分享产物只写探测过的环境表述。

**场景规则**

以下 18 条只在特定场景触发，正文单独维护，完整条目见 [scenario-rules.md](scenario-rules.md)（英文：[scenario-rules.en.md](scenario-rules.en.md)）：

- **配图与白板**：关系、流程、结构才配图；静态结构用 mermaid，动态演示走 visualize；手改与白板走 Excalidraw。
- **交付物版式**：最终渲染器为准；支撑材料只用既定基准；改写前锁定下限；版式层级按用户给定；合稿先合并重复；docx 公式用 mathtext。
- **派生与宿主数据**：派生值从源头生成；写宿主库删除标记前验证差集语义。
- **本地判断栈**：jev 走本机 Ollama；Jev 提问带业务背景与判定依据。
- **门禁结论**：扫描无结论要登记；门禁跑到 clear；跑不干净就停手。
- **本机桌面**：flatpak 默认 `--user`；Clash 只改 Merge.yaml 源头层；X 诊断先查连接上限。

## 用法

1. 把 `AGENTS.md` 复制成你的全局指令文件（如 `~/.zcode/AGENTS.md` 或 `~/.claude/CLAUDE.md`），或放进某个项目根目录——项目级优先。
2. 场景规则按需带入：把 `scenario-rules.md` 放在同一目录，或只保留你实际会触发的条目。
3. 「本机操作约定」与「边界」两节含作者本机的条目（提权方式、临时路径、Motrix、Sayline）。移植时替换成你自己的实况；涉及具体机器的表述写成「先探测、缺失时降级」。
4. 规则贵精不贵多——留不下的规则只会稀释真正重要的那些。

## 配套工具

规则正文依赖下面这些东西。前两项是公开项目，链接直接给官方来源；第三项是 Linux 提权，脚本随本仓库一起提供。

- **ZCode**——规则就是为它写的，原则 1 依赖它的提问工具。官网 <https://zcode.z.ai/>，源码 <https://github.com/zai-org/ZCode>。
- **Motrix**——「下载统一走 Motrix」那节的工具本体，一个跨平台下载器。官网 <https://motrix.app/>，源码 <https://github.com/agalwood/Motrix>。规则里的 Motrix 操作用它自己的 CLI 或接口。
- **polkit 免密提权**——`pkexec` 默认每次都弹密码，无人值守的脚本会卡死在那里。本仓库带一个脚本，把 polkit 的**通用 action** 授权给指定组，让 `pkexec bash -c '...'` 免密可用：[`companion/polkit-nopasswd.sh`](../companion/polkit-nopasswd.sh)。先用 `--dry-run` 看它打算写什么，`--uninstall` 撤回；自定义 `--file` 安装时，卸载要传同一路径。polkit 自身文档见 <https://polkit.pages.freedesktop.org/polkit/>。

⚠️ 那个 pkexec 脚本等于让指定组的成员**免密拿到 root**。这正是它的用途，也正是它的风险——只在确实需要无人值守 root 的机器上用，并且把那个组保持得尽量小。

## 相关

同一问题上的其它做法，可供对比：

- [agentsmd/agents.md](https://github.com/agentsmd/agents.md)——本文件遵循的 AGENTS.md 开放格式。
- [steipete/agent-rules](https://github.com/steipete/agent-rules)（已归档）——一个体量大得多的个人规则集。
- [ciembor/agent-rules-books](https://github.com/ciembor/agent-rules-books)——从经典工程书里提炼出的规则。

## 许可

规则与文档 © 2026 climashscape，采用 [CC BY 4.0](../LICENSE) 许可；`companion/` 下的软件代码采用 [MIT](../LICENSE-CODE) 许可。自由使用、修改与再分发；保留署名并注明改动。

## English

My coding-agent collaboration rules. Resident rules live in [AGENTS.en.md](../AGENTS.en.md) (Chinese: [AGENTS.md](../AGENTS.md)); the 18 scenario-only rules live in [scenario-rules.en.md](scenario-rules.en.md) (Chinese: [scenario-rules.md](scenario-rules.md)). **Written for [ZCode](https://zcode.z.ai/) and tuned to a Linux desktop.**

The idea in one line: **every rule is a real constraint, so keep them few — verification and questions scale with the blast radius of the action.**

### What is platform-specific

Everything else is agent- and OS-agnostic; these parts are not:

- **ZCode** — principle 1 is built around ZCode's asking tool (`AskUserQuestion`), including the trap that text written before the question gets collapsed and never read. Retarget it if your agent asks differently.
- **Linux desktop** — the `本机操作约定（Linux）` section: `pkexec` for root commands, batch artifacts under `/tmp/<task>/`, and a safer process-killing convention. Drop or rewrite it on macOS or Windows.
- **Author-local tools** — the local section names Sayline and Motrix; `jev` is in the scenario rules. They are examples from the author's setup, not requirements. Replace them with your own equivalents.
- **License layering** — rules and docs are CC BY 4.0; software under `companion/` is MIT. Reuse the prose under CC BY 4.0 with attribution, and the scripts under MIT.

### Contents

Five sections of resident rules, seventeen collaboration principles; full rules in [AGENTS.md](../AGENTS.md). The 18 scenario-only rules are in [scenario-rules.en.md](scenario-rules.en.md).

**Collaboration principles**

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

**Work preferences**

- **Language and style**: Chinese dialogue; English for outward-facing artifacts, terse.
- **Syntax**: one idea per sentence; active voice; one name per thing throughout; at most 6 sentences per paragraph; numbered lists for steps; facts, inferences and recommendations stated separately; never drop a necessary condition or exception for brevity.
- **Professional register**: map colloquial input to professional concepts and standard terms before executing; state conclusions in domain terminology, never restating colloquial input verbatim.
- **Paraphrase within the original wording and scope**: quoted speech stays verbatim, or becomes paraphrase when doubtful; paraphrasing neither tightens nor loosens the condition; label inferences with their source and uncertainty.
- **Cite only what you actually searched**: verify the source exists, is reachable, supports the claim and has standing; leave out anything irrelevant, unsupportive or unauthoritative — never fabricate or pad.
- **Conclusion first**: conclusion first, details after; formatting scales with the complexity of the content.
- **Deliver local results with an entry point**: give absolute-path Markdown links directly in the reply; don't open a window proactively, don't wait to be asked.
- **Report around value**: organize reports around the value that holds; keep only the main line; claims stay within evidence and disclose uncertainty honestly.
- **Public repositories carry only what users need**: apply the allowlist before committing, pushing, creating a public repository, or writing README, comments, CHANGELOG or commit messages. The allowlist is usage docs, license, source and packaging-required files; architecture docs, design notes, verification records, planning and agent-collaboration files stay local. Content already published must be removed through history rewriting before it counts as withdrawn.
- **Layer documentation by ownership**: each kind of fact gets exactly one owning document, which states the current contract and its acceptance criteria; process belongs in git and state files.
- **Define acceptance criteria before change**: decide what evidence proves success and what proves failure; when the criteria are unclear, design first and change after; prefer paths that can be fully verified.
- **Enforce architecture constraints at build time**: dependency direction, module ownership and test registration are enforced by build-time checks, not by review memory.
- **Operation deliverables include commands and acceptance**: include copy-pasteable commands + acceptance criteria; for high-blast-radius operations add known pitfalls + a rollback plan; mark commands not actually run as unverified.
- **Design artifacts for the future**: only when the reuse case is concrete, generalize and tool the artifact so later changes get cheaper.
- **Show the full end state first**: present the complete end state and what it takes to build it; staging is a delivery path, not a reason to lower the target.
- **Separate with whitespace and hierarchy**: user-facing artifacts ship without divider rules by default; an exception must be deliberately designed, fit the composition and be genuinely needed; use spacing, headings, lists and layout instead.
- **Adjudicate conflicting historical sources point by point**: primary sources first; anything undecided stays listed as unresolved.
- **Report long probes in segments**: on long-running probes and blocking work, report interim findings and paths already tried after each segment.

**Tool discipline**

- **Writing and reading**: all file writes through Write/Edit; Bash reads and runs only; Read before editing. This constrains the agent's edits to repository content; a shipped installer writing system configuration at runtime is out of scope.
- **Faults and data**: back off and retry; read-only queries; rollback-friendly third-party patches; periodic reconciliation; stop on write anomalies; stable config keys.
- **Browser and platform**: prefer the built-in browser for configuration; confirm the artifact before re-dispatching a filtered generation; sweep references after moves.
- **Quality gates**: transcription quality gate (any high-frequency repeated line); write long documents whole, then verify the tail; validate numbers first; fix toolchains at the source; verify downloads; invoke a Skill whenever the task touches its scope.
- **Tasks and dependencies**: run long tasks in the background; pass explicit argv; check peerDependencies before adopting an SDK.
- **Exposure audit**: assess declarative, behavioral, structural, fingerprint, temporal and residue surfaces for inferable information and attributability; inspect source and artifacts alike.

**Local machine conventions (Linux)**

- **Downloads and local stack**: Motrix; Sayline ASR.
- **Privilege and processes**: `pkexec` and passwordless scope; confirm PID with `pgrep` before `kill`; monitor background jobs with bounded polling.
- **Temp files and backups**: `/tmp/<task>/`; scan every layer before deleting or reorganising; backup freshness checks.
- **Gates and blocks**: pre-push gate; triage security-hook blocks; split false positives; switch to a legitimate design when blocked; let the commit gate run.
- **Desktop and network**: guard against in-memory write-back; snapshot device configs; keep tests away from shared state; isolate dev instances; database fields, provider parameters, 402, log sampling, venv.

**Boundaries**

- **Privacy and data sovereignty**: explain data flows before sending; credentials stay outside the context; shell outputs key names or hashes only; filter personal fields before generating outward content.
- **Publishing**: diagnose live incidents read-only; signatures follow the user; noreply email for public commits; shareable artifacts state only probed environment facts.

**Scenario rules**

These 18 rules apply only in specific scenarios and are kept in [scenario-rules.en.md](scenario-rules.en.md) (Chinese: [scenario-rules.md](scenario-rules.md)):

- **Diagrams and whiteboards**: diagrams for relations, flows and structures; static structure uses Mermaid, dynamic demos use visualize; hand-editing and whiteboards use Excalidraw.
- **Deliverable layout**: the final renderer is the authority; supporting material uses the established baseline only; lock lower bounds before rewriting; layout hierarchy follows the user's specification; merge duplicates before expanding; pre-render docx formulas with mathtext.
- **Derived values and host data**: derive values at the source; verify set-difference semantics before writing deletion marks into a host database.
- **Local judgment stack**: jev runs on local Ollama; include business background and judgment criteria in Jev questions.
- **Gate conclusions**: log scans with no conclusion; run the gate to an explicit clear; stop when the gate won't come clean.
- **Local desktop**: flatpak apps install per-user by default; Clash changes go to the Merge.yaml source layer only; check the X client connection limit first when diagnostics can't connect.

### Usage

1. Copy `AGENTS.md` to your global instruction file (e.g. `~/.zcode/AGENTS.md` or `~/.claude/CLAUDE.md`), or into a project root — project-level rules win.
2. Bring in the scenario rules as needed: keep `scenario-rules.md` next to `AGENTS.md`, or keep only the entries you will actually trigger.
3. The local-machine and boundary sections carry author-specific items (privilege escalation, temp paths, Motrix, Sayline). Replace them with your own reality; where a statement is machine-specific, write it as "probe first, degrade if missing".
4. Rules you won't enforce dilute the ones you will. Cut them.

### Companion tools

The rules lean on these. The first two are public projects — links go to the official sources; the third is a Linux privilege-escalation setup, and the script ships with this repository.

- **ZCode** — the agent these rules were written for; principle 1 relies on its asking tool. Site <https://zcode.z.ai/>, source <https://github.com/zai-org/ZCode>.
- **Motrix** — the cross-platform download manager behind the "downloads go through Motrix" convention. Site <https://motrix.app/>, source <https://github.com/agalwood/Motrix>. Use Motrix's own CLI or API.
- **Passwordless pkexec** — `pkexec` asks for a password every time, which stalls unattended scripts. This repository ships a script that grants polkit's **generic action** to a group, so `pkexec bash -c '...'` works unattended: [`companion/polkit-nopasswd.sh`](../companion/polkit-nopasswd.sh). Run it with `--dry-run` first to see what it would write, and `--uninstall` to revoke; when installing with a custom `--file`, pass the same path to uninstall. Polkit's own documentation: <https://polkit.pages.freedesktop.org/polkit/>.

⚠️ The pkexec script gives every member of the chosen group passwordless root. That is the point, and the risk — use it only where unattended root is genuinely required, and keep that group small.

### Related

Other takes on the same problem, if you want something different:

- [agentsmd/agents.md](https://github.com/agentsmd/agents.md) — the open AGENTS.md format this file follows.
- [steipete/agent-rules](https://github.com/steipete/agent-rules) (archived) — a much larger personal ruleset.
- [ciembor/agent-rules-books](https://github.com/ciembor/agent-rules-books) — rules distilled from classic engineering books.

### License

Rules and documentation © 2026 climashscape, licensed under [CC BY 4.0](../LICENSE); software under `companion/` is licensed under [MIT](../LICENSE-CODE). Reuse, modify and redistribute freely; keep the attribution and indicate changes.
