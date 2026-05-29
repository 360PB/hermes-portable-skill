# Hermes Portable Skill

一键构建 Hermes Agent 便携包 —— 无需安装 Python，复制即用。

## 功能

- 内置 Python 3.12 嵌入版（免安装）
- 预装好 hermes-agent 及全部依赖
- 国内 pip 镜像加速（清华大学）
- 一键启动脚本 `start.bat`
- 一键升级脚本 `update.bat`
- 镜像重配脚本 `configure-mirrors.bat`

## 使用方法

### 方式一：使用本 Skill 自动构建

在 Claude Code 中触发 `hermes-portable-skill`，它会自动完成所有步骤。

### 方式二：手动运行脚本

```bash
# 1. 下载并配置
./scripts/setup.sh

# 2. 打包为 ZIP
./scripts/package.sh
```

### 方式三：Windows 直接执行

```batch
scripts\build.bat
```

## 包目录结构

```
hermes-portable/
├── python/              # 嵌入版 Python + 已装依赖
│   ├── python.exe
│   ├── Scripts/         # pip、hermes 命令
│   └── pip.ini          # 国内镜像配置
├── start.bat            # 一键启动 Hermes
├── update.bat           # 一键升级 Hermes
├── configure-mirrors.bat # 重新配置镜像
└── README.md
```

## 分发后使用

1. 解压 `hermes-portable.zip` 到任意目录
2. 双击 `start.bat`
3. 无需安装 Python，无需管理员权限

## 镜像源

| 包管理器 | 镜像源 | 提供商 |
|---------|--------|--------|
| pip | pypi.tuna.tsinghua.edu.cn | 清华大学 |
| npm | registry.npmmirror.com | 淘宝 |
| GitHub clone | gitclone.com/github.com | GitClone |

## 依赖

- Windows 10/11 (x64)
- 约 200MB 磁盘空间
- Visual C++ Redistributable（目标机器需要）

## 许可证

MIT
