@echo off
chcp 65001 >nul
echo ================================================
echo    Word转Markdown转换器 - 自动打包脚本
echo ================================================

REM 检查Python是否安装
python --version >nul 2>&1
if %errorlevel% neq 0 (
    echo ❌ 错误：未找到Python，请先安装Python 3.9+
    echo 下载地址：https://www.python.org/
    pause
    exit /b 1
)

echo ✅ Python检查通过

REM 安装必要的包
echo 📦 安装依赖包...
pip install pyinstaller requests

REM 下载Pandoc（可选，程序会自动下载）
echo 📥 下载Pandoc...
if not exist "pandoc-temp" mkdir pandoc-temp
cd pandoc-temp

REM 使用Python下载Pandoc
python -c "
import urllib.request
import zipfile
import os

url = 'https://github.com/jgm/pandoc/releases/download/3.1.8/pandoc-3.1.8-windows-x86_64.zip'
print('下载Pandoc...')
urllib.request.urlretrieve(url, 'pandoc.zip')
print('解压Pandoc...')
with zipfile.ZipFile('pandoc.zip', 'r') as zip_ref:
    zip_ref.extractall('.')

# 查找pandoc.exe
for root, dirs, files in os.walk('.'):
    for file in files:
        if file == 'pandoc.exe':
            import shutil
            shutil.copy(os.path.join(root, file), '../pandoc.exe')
            print('Pandoc准备完成')
            break
"

cd ..

REM 清理之前的构建
echo 🧹 清理旧文件...
if exist "dist" rmdir /s /q "dist"
if exist "build" rmdir /s /q "build"
if exist "*.spec" del /q "*.spec"

REM 创建PyInstaller配置
echo 📝 创建打包配置...
echo # -*- mode: python ; coding: utf-8 -*- > build.spec
echo block_cipher = None >> build.spec
echo. >> build.spec
echo a = Analysis( >> build.spec
echo     ['word-to-markdown.py'], >> build.spec
echo     pathex=[], >> build.spec
echo     binaries=[('pandoc.exe', '.')] if os.path.exists('pandoc.exe') else [], >> build.spec
echo     datas=[], >> build.spec
echo     hiddenimports=['urllib.request', 'zipfile', 'threading', 'tempfile'], >> build.spec
echo     hookspath=[], >> build.spec
echo     hooksconfig={}, >> build.spec
echo     runtime_hooks=[], >> build.spec
echo     excludes=[], >> build.spec
echo     win_no_prefer_redirects=False, >> build.spec
echo     win_private_assemblies=False, >> build.spec
echo     cipher=block_cipher, >> build.spec
echo     noarchive=False, >> build.spec
echo ^) >> build.spec
echo. >> build.spec
echo pyz = PYZ(a.pure, a.zipped_data, cipher=block_cipher^) >> build.spec
echo. >> build.spec
echo exe = EXE( >> build.spec
echo     pyz, >> build.spec
echo     a.scripts, >> build.spec
echo     a.binaries, >> build.spec
echo     a.zipfiles, >> build.spec
echo     a.datas, >> build.spec
echo     [], >> build.spec
echo     name='Word转Markdown', >> build.spec
echo     debug=False, >> build.spec
echo     bootloader_ignore_signals=False, >> build.spec
echo     strip=False, >> build.spec
echo     upx=True, >> build.spec
echo     upx_exclude=[], >> build.spec
echo     runtime_tmpdir=None, >> build.spec
echo     console=True, >> build.spec
echo     disable_windowed_traceback=False, >> build.spec
echo     argv_emulation=False, >> build.spec
echo     target_arch=None, >> build.spec
echo     codesign_identity=None, >> build.spec
echo     entitlements_file=None, >> build.spec
echo ^) >> build.spec

REM 开始打包
echo 🚀 开始打包...
pyinstaller build.spec

REM 检查打包结果
if exist "dist\Word转Markdown.exe" (
    echo.
    echo ========================================
    echo 🎉 打包成功！
    echo ========================================
    echo 📁 可执行文件位置: dist\Word转Markdown.exe
    echo 📊 文件大小:
    for %%I in ("dist\Word转Markdown.exe") do echo    %%~zI 字节
    echo.
    echo 📋 使用说明：
    echo 1. 无需安装任何额外软件
    echo 2. 双击运行 Word转Markdown.exe
    echo 3. 输入包含Word文档的文件夹路径
    echo 4. 程序会自动转换所有.doc和.docx文件
    echo.
    echo 🎯 特性：
    echo • 内置Pandoc，无需单独安装
    echo • 显示详细转换进度
    echo • 自动提取并整理图片
    echo • 支持中文路径和文件名
    echo ========================================
) else (
    echo ❌ 打包失败，请检查错误信息
    if exist "build.log" (
        echo 错误日志：
        type build.log
    )
)

REM 清理临时文件
echo 🧹 清理临时文件...
if exist "pandoc-temp" rmdir /s /q "pandoc-temp"
if exist "pandoc.exe" del /q "pandoc.exe"
if exist "build.spec" del /q "build.spec"

echo.
echo 按任意键退出...
pause