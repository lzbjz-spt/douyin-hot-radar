# 🎯 抖音热点雷达

一个现代化的抖音热点数据可视化网站，基于AI新闻雷达UI设计，实时展示抖音热门话题。

## ✨ 功能特性

- **🎨 现代化UI设计** - 基于AI新闻雷达的暗色主题设计
- **📊 实时热点展示** - 展示抖音实时热门话题
- **🔍 智能搜索筛选** - 支持关键词搜索和多种筛选条件
- **📈 数据可视化** - 热度值可视化展示
- **🔄 自动更新** - GitHub Actions定时抓取最新数据
- **📱 响应式设计** - 适配手机、平板和桌面设备
- **🎯 排名系统** - 根据热度自动排名
- **📤 数据导出** - 支持JSON格式数据导出

## 🚀 快速开始

### 在线访问
访问部署在GitHub Pages的网站：
[https://你的用户名.github.io/douyin-hot-radar/](https://你的用户名.github.io/douyin-hot-radar/)

### 本地运行
```bash
# 克隆项目
git clone https://github.com/你的用户名/douyin-hot-radar.git

# 进入项目目录
cd douyin-hot-radar

# 使用本地服务器运行（Python）
python -m http.server 8000

# 或者使用Node.js
npx serve .
```

然后在浏览器中访问：`http://localhost:8000`

## 📁 项目结构

```
douyin-hot-radar/
├── index.html          # 主页面
├── style.css           # 样式文件
├── script.js           # JavaScript逻辑
├── data/
│   └── hotlist.json    # 热点数据文件
├── .github/
│   └── workflows/
│       └── fetch-hotlist.yml  # GitHub Actions工作流
├── README.md           # 项目说明
└── LICENSE             # 开源许可证
```

## 🔧 技术栈

- **前端**: HTML5, CSS3, JavaScript (ES6+)
- **样式**: CSS Grid, Flexbox, CSS Custom Properties
- **数据**: JSON, RESTful API
- **部署**: GitHub Pages, GitHub Actions
- **工具**: Font Awesome图标, 现代浏览器API

## 📊 数据源

项目使用多个API源获取抖音热点数据：
1. 今日热榜API
2. 备用API1
3. 备用API2

如果所有API都不可用，会自动生成模拟数据确保网站正常运行。

## ⚙️ 自动更新

项目使用GitHub Actions定时抓取数据：
- **频率**: 每30分钟自动更新一次
- **触发**: 定时任务 + 手动触发 + 代码推送
- **流程**: 抓取数据 → 验证格式 → 提交更新

## 🎨 设计特色

### 颜色主题
- 主色调: `#6366f1` (靛蓝色)
- 背景: 深色渐变主题
- 卡片: 毛玻璃效果 + 阴影

### 排名系统
- **🥇 第1名**: 金色渐变
- **🥈 第2名**: 银色渐变  
- **🥉 第3名**: 铜色渐变
- **🏅 4-10名**: 紫色渐变
- **📊 其他**: 蓝色渐变

### 交互功能
- 实时搜索筛选
- 热度排序
- 标签过滤
- 一键复制链接
- 数据导出
- 响应式布局

## 📱 响应式设计

- **桌面端**: 4列网格布局
- **平板端**: 2列网格布局
- **手机端**: 1列垂直布局

## 🔄 开发工作流

1. **数据抓取**: GitHub Actions定时运行Python脚本
2. **数据验证**: 检查JSON格式和数据完整性
3. **自动提交**: 将更新后的数据提交到仓库
4. **自动部署**: GitHub Pages自动部署最新版本

## 🛠️ 本地开发

### 环境要求
- Python 3.8+
- 现代浏览器 (Chrome 90+, Firefox 88+, Safari 14+)

### 开发命令
```bash
# 安装依赖
pip install requests beautifulsoup4

# 手动运行数据抓取脚本
python scripts/fetch_hotlist.py

# 本地测试
python -m http.server 8000
```

## 📈 性能优化

- **懒加载**: 图片和资源懒加载
- **缓存**: 浏览器缓存策略
- **压缩**: CSS/JS文件压缩
- **CDN**: 使用CDN加载图标库
- **PWA**: 支持渐进式Web应用

## 🔒 安全特性

- **CSP**: 内容安全策略
- **HTTPS**: 强制HTTPS连接
- **输入验证**: 用户输入验证和转义
- **API安全**: API密钥保护

## 🌐 浏览器支持

- Chrome 90+
- Firefox 88+
- Safari 14+
- Edge 90+
- Opera 76+

## 📄 许可证

本项目采用 MIT 许可证 - 查看 [LICENSE](LICENSE) 文件了解详情。

## 🤝 贡献指南

1. Fork 项目
2. 创建功能分支 (`git checkout -b feature/AmazingFeature`)
3. 提交更改 (`git commit -m 'Add some AmazingFeature'`)
4. 推送到分支 (`git push origin feature/AmazingFeature`)
5. 开启 Pull Request

## 📞 联系支持

- **问题反馈**: [GitHub Issues](https://github.com/你的用户名/douyin-hot-radar/issues)
- **功能建议**: [GitHub Discussions](https://github.com/你的用户名/douyin-hot-radar/discussions)

## 🙏 致谢

- 感谢 [AI新闻雷达](https://lzbjz-spt.github.io/ai-news-radar) 的UI设计灵感
- 感谢所有数据API提供者
- 感谢GitHub提供的免费托管服务

---

**🎯 抖音热点雷达 - 实时掌握抖音热点趋势**