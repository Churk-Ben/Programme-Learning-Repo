# 两种方式绘制正八边形

使用 Python 标准库 `turtle`，不需要安装第三方依赖。运行后会在同一窗口并排绘制两个边长为 100 的正八边形。

1. **循环绘制**：重复 8 次「前进一个边长、左转 45°」。45° 是正八边形的外角（360° ÷ 8），内角为 135°。
2. **circle 绘制**：调用 `pen.circle(radius, steps=8)`，用 8 条线段绘制圆内接正八边形。外接圆半径通过 `边长 / (2 × sin(π / 8))` 计算，因此两种方法的边长相同。

## 创建虚拟环境

在当前目录运行（本项目已创建 `.venv`）：

```powershell
uv venv .venv
```

## 运行

```powershell
uv run --no-project main.py
```

也可以直接使用虚拟环境中的 Python：

```powershell
.\.venv\Scripts\python.exe main.py
```

绘图完成后，关闭绘图窗口即可退出。程序需要桌面图形环境和支持 Tk 的 Python。
