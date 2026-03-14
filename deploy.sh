#!/bin/bash

# 🚀 抖音热点雷达一键部署脚本
# 作者: 抖音热点雷达项目
# 版本: 1.0.0

set -e  # 遇到错误时退出

echo "🎯 抖音热点雷达一键部署脚本"
echo "=" * 50

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 函数：打印带颜色的消息
print_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# 函数：检查命令是否存在
check_command() {
    if ! command -v $1 &> /dev/null; then
        print_error "命令 '$1' 未找到，请先安装"
        exit 1
    fi
}

# 函数：检查GitHub仓库是否存在
check_github_repo() {
    local repo_url=$1
    if curl -s --head "$repo_url" | grep -q "HTTP/2 200"; then
        return 0
    else
        return 1
    fi
}

# 函数：询问用户输入
ask_input() {
    local prompt=$1
    local var_name=$2
    read -p "$prompt: " $var_name
}

# 函数：确认操作
confirm() {
    local prompt=$1
    read -p "$prompt (y/N): " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        return 0
    else
        return 1
    fi
}

# 主部署函数
main() {
    print_info "开始部署抖音热点雷达..."
    
    # 检查必要命令
    print_info "检查系统依赖..."
    check_command git
    check_command curl
    
    # 获取用户信息
    echo
    print_info "请提供GitHub信息："
    ask_input "你的GitHub用户名" GITHUB_USERNAME
    ask_input "仓库名称（默认: douyin-hot-radar）" REPO_NAME
    REPO_NAME=${REPO_NAME:-douyin-hot-radar}
    
    # 构建仓库URL
    REPO_URL="https://github.com/$GITHUB_USERNAME/$REPO_NAME.git"
    PAGES_URL="https://$GITHUB_USERNAME.github.io/$REPO_NAME"
    
    # 检查仓库是否存在
    print_info "检查GitHub仓库..."
    if check_github_repo "https://github.com/$GITHUB_USERNAME/$REPO_NAME"; then
        print_success "仓库已存在: $REPO_URL"
    else
        print_error "仓库不存在，请先在GitHub创建仓库: $REPO_NAME"
        if confirm "是否打开GitHub创建仓库页面？"; then
            open "https://github.com/new"
        fi
        exit 1
    fi
    
    # 选择部署方式
    echo
    print_info "选择部署方式："
    echo "1. 自动部署（推荐）"
    echo "2. 手动部署"
    read -p "请输入选项 (1/2): " DEPLOY_METHOD
    
    case $DEPLOY_METHOD in
        1)
            auto_deploy
            ;;
        2)
            manual_deploy_instructions
            ;;
        *)
            print_error "无效选项"
            exit 1
            ;;
    esac
}

# 自动部署函数
auto_deploy() {
    print_info "开始自动部署..."
    
    # 克隆仓库
    print_info "克隆仓库..."
    if [ -d "$REPO_NAME" ]; then
        print_warning "目录 '$REPO_NAME' 已存在"
        if confirm "是否删除并重新克隆？"; then
            rm -rf "$REPO_NAME"
            git clone "$REPO_URL" "$REPO_NAME"
        else
            cd "$REPO_NAME"
            git pull origin main
        fi
    else
        git clone "$REPO_URL" "$REPO_NAME"
    fi
    
    cd "$REPO_NAME"
    
    # 复制项目文件
    print_info "复制项目文件..."
    
    # 创建目录结构
    mkdir -p data scripts .github/workflows
    
    # 复制文件（这里需要根据实际情况调整）
    # 假设当前目录是项目根目录
    print_info "请将以下文件复制到 '$REPO_NAME' 目录："
    echo "  - index.html"
    echo "  - style.css"
    echo "  - script.js"
    echo "  - README.md"
    echo "  - LICENSE"
    echo "  - data/hotlist.json"
    echo "  - scripts/fetch_hotlist.py"
    echo "  - .github/workflows/fetch-hotlist.yml"
    echo "  - DEPLOYMENT.md"
    
    if confirm "是否已复制所有文件？"; then
        # 检查必要文件是否存在
        REQUIRED_FILES=("index.html" "style.css" "script.js" "data/hotlist.json")
        for file in "${REQUIRED_FILES[@]}"; do
            if [ ! -f "$file" ]; then
                print_error "必要文件 '$file' 不存在"
                exit 1
            fi
        done
        
        print_success "所有文件检查通过"
    else
        print_warning "请手动复制文件后重新运行脚本"
        exit 1
    fi
    
    # 提交更改
    print_info "提交更改到GitHub..."
    git add .
    
    if git diff --cached --quiet; then
        print_warning "没有更改需要提交"
    else
        git commit -m "🎉 自动部署：抖音热点雷达完整项目"
        git push origin main
        print_success "代码已推送到GitHub"
    fi
    
    # 启用GitHub Pages
    print_info "配置GitHub Pages..."
    print_info "请手动完成以下步骤："
    echo "1. 访问: https://github.com/$GITHUB_USERNAME/$REPO_NAME/settings/pages"
    echo "2. 在 'Source' 部分选择:"
    echo "   - Branch: main"
    echo "   - Folder: / (root)"
    echo "3. 点击 Save"
    echo "4. 等待几分钟让GitHub Pages部署完成"
    
    # 启用GitHub Actions
    print_info "配置GitHub Actions..."
    print_info "请手动完成以下步骤："
    echo "1. 访问: https://github.com/$GITHUB_USERNAME/$REPO_NAME/actions"
    echo "2. 点击 '抓取抖音热点数据' 工作流"
    echo "3. 点击 'Enable workflow'"
    echo "4. 工作流会自动开始运行"
    
    # 显示部署完成信息
    echo
    print_success "🎉 部署完成！"
    echo
    echo "📊 部署摘要："
    echo "  - 仓库地址: $REPO_URL"
    echo "  - 网站地址: $PAGES_URL"
    echo "  - 数据更新: GitHub Actions自动运行"
    echo
    echo "🔧 后续步骤："
    echo "  1. 访问网站测试功能"
    echo "  2. 检查GitHub Actions运行状态"
    echo "  3. 根据需要修改配置"
    echo
    echo "📞 技术支持："
    echo "  - 查看 DEPLOYMENT.md 获取详细指南"
    echo "  - 查看 README.md 了解项目功能"
    echo
    echo "🚀 祝你使用愉快！"
}

# 手动部署说明
manual_deploy_instructions() {
    echo
    print_info "📋 手动部署步骤："
    echo
    echo "1. 📁 克隆仓库到本地："
    echo "   git clone $REPO_URL"
    echo "   cd $REPO_NAME"
    echo
    echo "2. 📄 复制项目文件："
    echo "   将以下文件复制到仓库目录："
    echo "   - index.html"
    echo "   - style.css"
    echo "   - script.js"
    echo "   - README.md"
    echo "   - LICENSE"
    echo "   - data/hotlist.json"
    echo "   - scripts/fetch_hotlist.py"
    echo "   - .github/workflows/fetch-hotlist.yml"
    echo "   - DEPLOYMENT.md"
    echo
    echo "3. 📤 提交到GitHub："
    echo "   git add ."
    echo "   git commit -m '🎉 初始提交：抖音热点雷达完整项目'"
    echo "   git push origin main"
    echo
    echo "4. ⚙️ 启用GitHub Pages："
    echo "   访问: https://github.com/$GITHUB_USERNAME/$REPO_NAME/settings/pages"
    echo "   设置 Source → Branch: main, Folder: / (root)"
    echo
    echo "5. 🔄 启用GitHub Actions："
    echo "   访问: https://github.com/$GITHUB_USERNAME/$REPO_NAME/actions"
    echo "   启用 '抓取抖音热点数据' 工作流"
    echo
    echo "6. 🌐 访问网站："
    echo "   $PAGES_URL"
    echo
    print_success "🎉 手动部署步骤完成！"
}

# 运行主函数
main "$@"