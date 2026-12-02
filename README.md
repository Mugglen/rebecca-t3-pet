# T3 桌宠

**右键桌宠，选择「切换角色」，即可在瑞贝卡、露易丝、橘福福和猫猫之间切换。** 下次启动会记住你的选择。

这是一个 Windows 桌面伴侣。Q 版角色出现在透明悬浮窗口里，通过姿势和简短提示告诉你 T3 Code 何时正在工作、需要回应、完成任务或遇到连接异常。

| 瑞贝卡 | 露易丝 | 橘福福 | 猫猫 |
| :---: | :---: | :---: | :---: |
| <img src="assets/rebecca-working-typing.gif" width="165" alt="瑞贝卡敲键盘"> | <img src="assets/characters/louise/working.gif" width="165" alt="露易丝持魔杖读书"> | <img src="assets/characters/ju-fufu/working.gif" width="165" alt="橘福福转动虎威爆米花炉"> | <img src="assets/characters/maomao/working.gif" width="165" alt="猫猫用药臼研磨药草"> |
| 在小终端上敲键盘 | 用杖尖轻划书页 | 摇动炉盖，爆出玉米花 | 一手扶药臼，一手研药 |
| [角色参考](references/INDEX.md) | [参考图库](references/louise/index.html) | [角色参考](references/ju-fufu/INDEX.md) | [参考图库](references/maomao/index.html) |

A Windows desktop companion with selectable characters for monitoring local T3 Code activity.

[快速开始](#快速开始) · [配置与排障](docs/RUNBOOK.md) · [验证记录](docs/VALIDATION.md) · [开发计划](docs/TICKETS.md)

## 能做什么

- **看见工作状态**：显示正在运行的任务数、待处理请求和连接状态；异步提问与任务运行可以同时显示。
- **角色动作**：每个角色都有工作动画和六种状态姿势。瑞贝卡沿用坐姿与敲键盘动画。
- **陪在桌面上**：透明无边框窗口，可拖动、缩放、置顶、回到主屏；右键菜单支持暂停动作和退出。
- **保持置顶选择**：开启置顶后，意外丢失窗口置顶标志时自动恢复，不抢焦点；手动关闭置顶、隐藏或最小化仍会被尊重。
- **连接异常可见**：显示断连、过期或版本不兼容；采集器意外退出时自动重试，收到新快照后恢复状态。
- **本机只读监控**：采集器只读 T3 的必要元数据，不读取聊天或命令正文，不修改 T3 的任务、数据库或审批结果。

这是可运行的 Windows v0.1 项目。状态采集与桌面窗口均已有实现；多屏/DPI、长期运行及其他机器部署仍在完善。

## 快速开始

### 1. 准备环境

| 项目 | 要求 |
| --- | --- |
| 系统 | Windows，支持 Windows PowerShell 5.1 / WPF |
| Python | Python 3.12+，采集器仅使用标准库，无需 `pip install` |
| T3 Code | 真实监控目前适配本机 **0.1.11**；演示模式不需要 T3 |
| 项目位置 | **D 盘**。当前启动器会检查盘符，运行数据、日志和临时文件都保存在项目内 |

桌宠无需模型、API key 或额外 GUI 框架。Python 和 T3 Code 需要自行准备；当前还没有独立安装包。

### 2. 配置项目

在包含启动器和 `assets` 的项目目录打开 PowerShell。首次配置时执行以下命令。

```powershell
Copy-Item config.example.json config.local.json
notepad config.local.json
```

将配置中的两个路径改为你机器上的实际位置；下面是示例，路径不会随仓库下载自动创建：

```json
{
  "python_path": "D:\\Projects\\.venv\\Scripts\\python.exe",
  "t3_home": "D:\\Projects\\tools\\T3CodeData\\Home",
  "poll_seconds": 2,
  "project_ids": [],
  "scale": 1.0,
  "topmost": true
}
```

`python_path` 指向真实的 Python 可执行文件；`t3_home` 指向包含 `userdata` 的 T3 数据目录。`project_ids` 留空表示监控当前适配器范围内的本机项目，填写项目 ID 可限制监控范围。`config.local.json` 不会提交到 Git。

### 3. 启动桌宠

- **真实监控**：先启动 T3 Code，再双击 [Start-Rebecca.cmd](Start-Rebecca.cmd)。
- **先看效果**：双击 [Demo-Rebecca.cmd](Demo-Rebecca.cmd)。仍需有效的 Python 路径，但不连接 T3，界面会明确标注演示。
- **切换角色**：右键角色，在「切换角色」子菜单选择名字。任务状态、窗口位置和暂停选择都会保留，首次启动默认显示瑞贝卡。
- **从旧版升级**：如果右键菜单没有「切换角色」，在旧窗口选择「退出」，再用上面的启动器打开新版。
- **操作与退出**：拖动角色移动位置，右键打开菜单；选择“退出”或按 Esc 关闭，并清理该实例启动的采集进程。

暂停动作时显示静态工作坐姿；GIF 缺失或损坏也会回退到静态图。更换素材后需重启桌宠。更多配置、日志位置和故障处理见 [运行说明](docs/RUNBOOK.md)。

## 如何工作

```text
本机 T3 Code
  ├─ 服务身份与版本核对
  └─ SQLite 元数据（只读）
          ↓
Python 采集器与状态归约
          ↓ 原子写入 JSON 快照
PowerShell 5.1 / WPF 桌宠
          ↓
角色姿势、工作 GIF、状态与请求计数
```

数据源采用显式适配的 T3 私有 schema，**不是稳定的公共状态 API**。升级 T3 后如果版本或结构不匹配，桌宠会显示不兼容；不能通过取消校验来假装正常连接。

本地配置、运行快照、日志、数据库与临时文件均由 `.gitignore` 排除。角色提示只反映采集器已支持的状态，不代替在 T3 中查看和处理请求。

## 当前边界

- 目前只验证本机 T3 0.1.11；远程环境不默认接入。
- secret/link 卡片及部分特殊等待语义尚未完整覆盖，见 [#11](https://github.com/Mugglen/rebecca-t3-pet/issues/11)。
- 多屏/DPI、透明区域点击命中和长期资源占用仍需人工验收。
- 工作状态已有逐帧动画；其他状态仍是静态姿势与整体动效。A–F 候选没有接入运行状态。
- 另一台机器上的便携部署尚未完成验证，当前通过源码启动。

已执行的检查与尚未验证的项目分别记录在 [VALIDATION.md](docs/VALIDATION.md)，模拟测试与实机证据分开列出。

## 开发与素材

| 入口 | 内容 |
| --- | --- |
| [完整规格](docs/SPEC.md) / [产品设计](docs/PRODUCT.md) | 功能范围、交互和验收目标 |
| [架构决策](docs/ARCHITECTURE.md) / [状态验证](docs/STATUS-SPIKE.md) | 采集、状态归约与桌面显示的设计依据 |
| [开发 tickets](docs/TICKETS.md) | 工作项和后续计划 |
| [运行与测试](docs/RUNBOOK.md#开发验证) / [审查记录](docs/REVIEW.md) | 本地验证命令、已发现问题与修复记录 |
| 角色素材记录 | [瑞贝卡](assets/GENERATION.md) · [露易丝](assets/characters/louise/GENERATION.md) · [橘福福](assets/characters/ju-fufu/GENERATION.md) · [猫猫](assets/characters/maomao/GENERATION.md) |
| [候选素材](assets/candidates/GENERATION.md) | 六张尚未启用的透明候选 PNG；图库 HTML 下载到本机后打开 |
| [参考来源](references/INDEX.md) / [美术规格](docs/ART-DIRECTION.md) | 角色参考与视觉方向；下载的参考原图不随仓库发布 |

实现采用 Python 标准库和 Windows PowerShell/WPF；CI 覆盖状态归约、适配器、桌面与 GIF 播放，以及采集进程的生命周期。开发约定见 [AGENTS.md](AGENTS.md)。

## 项目说明

这是非官方同人项目。角色及原作相关权利归各自权利人。
