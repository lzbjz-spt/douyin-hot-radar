@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion

:: 🚀 抖音热点雷达一键部署脚本 (Windows版本)
:: 作者: 抖音热点雷达项目
:: 版本: 1.0.0

echo.
echo 🎯 抖音热点雷达一键部署脚本
echo ========================================
echo.

:: 检查Git是否安装
where git >nul 2>nul
if errorlevel 1 (
    echo ❌ Git未安装，请先安装Git
    echo 下载地址: https://git-scm.com/download/win
    pause
    exit /b 1
)

:: 检查curl是否安装
where curl >nul 2>nul
if errorlevel 1 (
    echo ⚠️ curl未安装，部分功能可能受限
    echo 建议安装curl: https://curl.se/windows/
)

:: 获取用户信息
echo 📋 请提供GitHub信息：
echo.
set /p GITHUB_USERNAME="你的GitHub用户名: "
set /p REPO_NAME="仓库名称（默认: douyin-hot-radar）: "
if "%REPO_NAME%"=="" set REPO_NAME=douyin-hot-radar

:: 构建仓库URL
set REPO_URL=https://github.com/%GITHUB_USERNAME%/%REPO_NAME%.git
set PAGES_URL=https://%GITHUB_USERNAME%.github.io/%REPO_NAME%

echo.
echo 🔍 检查GitHub仓库...
powershell -Command "try { $response = Invoke-WebRequest -Uri 'https://github.com/%GITHUB_USERNAME%/%REPO_NAME%' -Method Head -UseBasicParsing; if ($response.StatusCode -eq 200) { exit 0 } else { exit 1 } } catch { exit 1 }"
if errorlevel 1 (
    echo ❌ 仓库不存在: %REPO_URL%
    echo.
    echo 📝 请先在GitHub创建仓库:
    echo 1. 访问: https://github.com/new
    echo 2. 仓库名称: %REPO_NAME%
    echo 3. 选择公开（Public）
    echo 4. 点击创建仓库
    echo.
    set /p CONTINUE="创建完成后按Enter继续..."
) else (
    echo ✅ 仓库已存在: %REPO_URL%
)

:: 选择部署方式
echo.
echo 📋 选择部署方式：
echo 1. 自动部署（推荐）
echo 2. 手动部署
echo.
set /p DEPLOY_METHOD="请输入选项 (1/2): "

if "%DEPLOY_METHOD%"=="1" (
    call :auto_deploy
) else if "%DEPLOY_METHOD%"=="2" (
    call :manual_deploy
) else (
    echo ❌ 无效选项
    pause
    exit /b 1
)

echo.
echo 🎉 部署完成！
echo.
echo 📊 部署摘要：
echo   仓库地址: %REPO_URL%
echo   网站地址: %PAGES_URL%
echo.
echo 🔧 后续步骤：
echo   1. 访问网站测试功能
echo   2. 检查GitHub Actions运行状态
echo   3. 根据需要修改配置
echo.
echo 📞 技术支持：
echo   查看 DEPLOYMENT.md 获取详细指南
echo   查看 README.md 了解项目功能
echo.
echo 🚀 祝你使用愉快！
pause
exit /b 0

:auto_deploy
echo.
echo 🚀 开始自动部署...
echo.

:: 克隆或更新仓库
if exist "%REPO_NAME%" (
    echo ⚠️ 目录 '%REPO_NAME%' 已存在
    set /p CONFIRM="是否删除并重新克隆？(y/N): "
    if /i "!CONFIRM!"=="y" (
        rmdir /s /q "%REPO_NAME%" 2>nul
        git clone "%REPO_URL%" "%REPO_NAME%"
    ) else (
        cd "%REPO_NAME%"
        git pull origin main
    )
) else (
    git clone "%REPO_URL%" "%REPO_NAME%"
)

cd "%REPO_NAME%"

:: 创建目录结构
echo 📁 创建目录结构...
mkdir data 2>nul
mkdir scripts 2>nul
mkdir .github\workflows 2>nul

:: 显示文件复制说明
echo.
echo 📄 请将以下文件复制到 '%REPO_NAME%' 目录：
echo   1. index.html
echo   2. style.css
echo   3. script.js
echo   4. README.md
echo   5. LICENSE
echo   6. data\hotlist.json
echo   7. scripts\fetch_hotlist.py
echo   8. .github\workflows\fetch-hotlist.yml
echo   9. DEPLOYMENT.md
echo.
set /p CONFIRM="复制完成后按Enter继续..."

:: 检查必要文件
echo 🔍 检查必要文件...
set MISSING_FILES=0
for %%F in (index.html style.css script.js data\hotlist.json) do (
    if not exist "%%F" (
        echo ❌ 文件不存在: %%F
        set /a MISSING_FILES+=1
    )
)

if !MISSING_FILES! gtr 0 (
    echo ❌ 缺少必要文件，请确保所有文件都已复制
    pause
    exit /b 1
)

echo ✅ 所有文件检查通过

:: 提交更改
echo 📤 提交更改到GitHub...
git add .
git commit -m "🎉 自动部署：抖音热点雷达完整项目" 2>nul || (
    echo ⚠️ 没有更改需要提交
)
git push origin main

echo ✅ 代码已推送到GitHub

:: 显示后续步骤
echo.
echo ⚙️ 请手动完成以下配置：
echo.
echo 1. 启用GitHub Pages：
echo    访问: https://github.com/%GITHUB_USERNAME%/%REPO_NAME%/settings/pages
echo    设置 Source → Branch: main, Folder: / (root)
echo.
echo 2. 启用GitHub Actions：
echo    访问: https://github.com/%GITHUB_USERNAME%/%REPO_NAME%/actions
echo    启用 '抓取抖音热点数据' 工作流
echo.
goto :eof

:manual_deploy
echo.
echo 📋 手动部署步骤：
echo.
echo 1. 📁 克隆仓库到本地：
echo    git clone %REPO_URL%
echo    cd %REPO_NAME%
echo.
echo 2. 📄 复制项目文件：
echo    将以下文件复制到仓库目录：
echo    - index.html
echo    - style.css
echo    - script.js
echo    - README.md
echo    - LICENSE
echo    - data\hotlist.json
echo    - scripts\fetch_hotlist.py
echo    - .github\workflows\fetch-hotlist.yml
echo    - DEPLOYMENT.md
echo.
echo 3. 📤 提交到GitHub：
echo    git add .
echo    git commit -m "🎉 初始提交：抖音热点雷达完整项目"
echo    git push origin main
echo.
echo 4. ⚙️ 启用GitHub Pages：
echo    访问: https://github.com/%GITHUB_USERNAME%/%REPO_NAME%/settings/pages
echo    设置 Source → Branch: main, Folder: / (root)
echo.
echo 5. 🔄 启用GitHub Actions：
echo    访问: https://github.com/%GITHUB_USERNAME%/%REPO_NAME%/actions
echo    启用 '抓取抖音热点数据' 工作流
echo.
echo 6. 🌐 访问网站：
echo    %PAGES_URL%
echo.
goto :eof