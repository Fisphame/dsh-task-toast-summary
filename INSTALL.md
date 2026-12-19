# 安装 dsh-task-toast-summary 1.0.3

面向 **DeepSeek Harness 官方桌面版（Windows）**。本版按 DSH `0.3.0-rc.4` 的接口核对，并在 `package.json` 声明 `engines.dsh: ^0.3.0-rc.4`。不需要管理员权限，也不需要联网。

## 如果要把安装步骤交给 dsh 自己执行

把下面整段复制给 dsh：

> 请帮我安装 DeepSeek Harness 桌面版的通知插件。先把压缩包解压到一个以后不会删除的固定目录（例如 `C:\plugins\dsh-task-toast-summary-1.0.3`），然后用**桌面版自带的 dsh 命令**执行 `dsh plugin --profile desktop add "<解压后的目录>"`。如果 PATH 里找不到 dsh，用桌面版「应用 → 管理 dsh 命令…」注册命令，或直接用安装目录里的 `resources\runtime\cli\bin\dsh.cmd`。装完告诉我，不要改动 profile 里其它插件的配置。

## 手动安装

1. **完全退出 DSH 桌面板**（关窗口可能只是隐藏到托盘，托盘图标也要退出）。
2. 解压压缩包，得到 `dsh-task-toast-summary-1.0.3/` 目录。放到一个以后不删的位置，例如 `C:\plugins\dsh-task-toast-summary-1.0.3`。
3. 打开 PowerShell，执行（把路径换成实际解压位置）：

   ```powershell
   dsh plugin --profile desktop add "C:\plugins\dsh-task-toast-summary-1.0.3"
   ```

   找不到 `dsh` 时，用桌面版安装目录下的命令，常见位置是：

   ```powershell
   & "C:\Program Files (x86)\DeepSeek Harness\resources\runtime\cli\bin\dsh.cmd" plugin --profile desktop add "C:\plugins\dsh-task-toast-summary-1.0.3"
   ```

   路径因安装方式而异；也可以先在桌面版菜单里点「应用 → 管理 dsh 命令…」把命令注册进 PATH。

4. 完全退出并重启 DSH 桌面板。点击直达依赖 Client 配套模块与浏览器端新版本；若当前界面仍缓存旧模块，请刷新界面或完整重启一次（托盘图标也要退出）。
5. 验证完成提醒：随便让 dsh 做一件小事，等这轮结束，右下角应出现标题「DSH 任务提醒」、正文以「已完成：」开头的通知。也可以在解压目录里跑：

   ```powershell
   node tools/send-test-toast.mjs "测试一下"
   ```

   如果系统通知被关掉，到 `设置 → 系统 → 通知` 里打开「DSH 任务提醒」的权限。

## 常见问题

- **装完没反应**：确认插件出现在 `设置 → 插件` 列表里，且 profile 是 `desktop`；确认已完全退出并重启桌面版。
- **通知发送者显示成 Windows PowerShell**：`registerAppId: false` 被设了，或注册表写入失败；查看 `%USERPROFILE%\.dsh\dsh-task-toast-summary\log.ndjson` 的 `app id registration failed` 记录，修正后重启。
- **点通知没把窗口拉起来**：检查 `focusOnClick` 是否为 `true`，并查看 `focus.log`；新版聚焦按记录的 DSH 可执行文件匹配，不再依赖窗口标题。
- **点通知只把窗口拉到前台，没有打开对应会话**：确认当前界面已刷新或重启以加载新版 `client.js`，且令牌未使用、未超过 24 小时。只有 Client 未加载、令牌已用/过期、会话已无法打开或 DSH 导航失败时才退回仅聚焦；处于专注助手等状态时还会受系统通知策略影响。
- **怎么验证等待提醒**：让模型触发一个需要你判断的问题或权限申请，先不要处理。约 1.5 秒后应只弹一次；先在 DSH 内快速回答一个请求则不应弹。
- **想少弹一点**：设 `suppressTurnEndAfterAsk: true`，本轮实际弹过询问/授权提醒后，就不再弹完成通知。

## 它会改动什么

- `%USERPROFILE%\.dsh\dsh-task-toast-summary\`：主日志、聚焦日志、通知暂存、点击处理器副本和只含随机令牌的临时点击交接文件。
- `HKCU\Software\Classes\AppUserModelId\Dsh.TaskToastSummary.Notify`：通知署名与图标。
- `HKCU\Software\Classes\dsh-task-toast-summary`：点击通知拉起窗口并交接一次性会话导航令牌的协议。
- 每次通知启动一个 powershell.exe，约 1 秒后退出。
- 在 DSH 已有的本机 Web 服务上注册只接受一次性随机令牌的同源导航消费入口，仍受 DSH 来源检查保护并兼容桌面版 IPC bridge；不新增监听端口，不访问外网，也不授予审批或回答权限。

不联网、不写系统目录、不需要管理员权限。

## 卸载

```
dsh plugin --profile desktop remove dsh-task-toast-summary
```

重启桌面版协议键不会自动删除，彻底清理方法见 `README.md`。
