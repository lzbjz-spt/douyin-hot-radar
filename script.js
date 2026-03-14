            this.showToast('数据刷新成功', 'success');
            console.log('✅ 数据刷新完成');
            
        } catch (error) {
            console.error('刷新数据失败:', error);
            this.showToast('刷新数据失败，请稍后重试', 'error');
        } finally {
            this.showLoading(false);
        }
    }
    
    exportData() {
        if (this.filteredData.length === 0) {
            this.showToast('没有数据可导出', 'warning');
            return;
        }
        
        const exportData = {
            timestamp: new Date().toISOString(),
            source: '抖音热点雷达',
            count: this.filteredData.length,
            data: this.filteredData.map(item => ({
                排名: item.rank,
                标题: item.title,
                热度值: item.hotValue,
                格式化热度: item.formattedHot,
                链接: item.url,
                标签: item.tags.join(', '),
                更新时间: item.formattedTime,
                描述: item.description
            }))
        };
        
        // 创建JSON文件
        const dataStr = JSON.stringify(exportData, null, 2);
        const dataBlob = new Blob([dataStr], { type: 'application/json' });
        
        // 创建下载链接
        const url = URL.createObjectURL(dataBlob);
        const a = document.createElement('a');
        a.href = url;
        a.download = `抖音热点数据_${new Date().toISOString().slice(0, 10)}.json`;
        
        // 触发下载
        document.body.appendChild(a);
        a.click();
        document.body.removeChild(a);
        URL.revokeObjectURL(url);
        
        this.showToast('数据导出成功', 'success');
        console.log('📤 数据导出完成');
    }
    
    resetFilters() {
        // 重置搜索框
        const searchInput = document.getElementById('search-input');
        searchInput.value = '';
        this.searchTerm = '';
        
        // 重置筛选按钮
        document.querySelectorAll('.filter-btn').forEach(btn => {
            btn.classList.remove('active');
            if (btn.dataset.filter === 'all') {
                btn.classList.add('active');
            }
        });
        this.currentFilter = 'all';
        
        // 重置排序
        document.getElementById('sort-select').value = 'hot-desc';
        this.sortBy = 'hot-desc';
        
        // 重置清除按钮
        document.getElementById('clear-search').classList.remove('visible');
        
        // 重新渲染
        this.filterAndRender();
        
        this.showToast('筛选条件已重置', 'info');
    }
    
    showAboutModal() {
        document.getElementById('about-modal').classList.add('active');
        document.body.style.overflow = 'hidden'; // 防止背景滚动
    }
    
    hideAboutModal() {
        document.getElementById('about-modal').classList.remove('active');
        document.body.style.overflow = ''; // 恢复背景滚动
    }
    
    async copyToClipboard(text) {
        try {
            await navigator.clipboard.writeText(text);
            return true;
        } catch (err) {
            console.error('复制失败:', err);
            
            // 降级方案
            const textArea = document.createElement('textarea');
            textArea.value = text;
            textArea.style.position = 'fixed';
            textArea.style.opacity = '0';
            document.body.appendChild(textArea);
            textArea.select();
            document.execCommand('copy');
            document.body.removeChild(textArea);
            return true;
        }
    }
    
    showToast(message, type = 'info') {
        // 移除现有的toast
        const existingToast = document.querySelector('.toast');
        if (existingToast) {
            existingToast.remove();
        }
        
        // 创建新的toast
        const toast = document.createElement('div');
        toast.className = `toast ${type}`;
        
        let icon = 'info-circle';
        switch (type) {
            case 'success': icon = 'check-circle'; break;
            case 'error': icon = 'exclamation-circle'; break;
            case 'warning': icon = 'exclamation-triangle'; break;
            default: icon = 'info-circle';
        }
        
        toast.innerHTML = `
            <i class="fas fa-${icon}"></i>
            <span class="toast-message">${this.escapeHtml(message)}</span>
        `;
        
        document.body.appendChild(toast);
        
        // 显示toast
        setTimeout(() => {
            toast.classList.add('show');
        }, 10);
        
        // 3秒后隐藏并移除
        setTimeout(() => {
            toast.classList.remove('show');
            setTimeout(() => {
                toast.remove();
            }, 300);
        }, 3000);
    }
    
    escapeHtml(text) {
        const div = document.createElement('div');
        div.textContent = text;
        return div.innerHTML;
    }
}

// 添加全局辅助函数
window.formatNumber = function(num) {
    if (num >= 100000000) {
        return (num / 100000000).toFixed(1) + '亿';
    } else if (num >= 10000) {
        return (num / 10000).toFixed(1) + '万';
    } else if (num >= 1000) {
        return (num / 1000).toFixed(1) + '千';
    }
    return num.toString();
};

window.formatDate = function(date) {
    const d = new Date(date);
    const now = new Date();
    const diff = now - d;
    const diffDays = Math.floor(diff / (1000 * 60 * 60 * 24));
    const diffHours = Math.floor(diff / (1000 * 60 * 60));
    const diffMinutes = Math.floor(diff / (1000 * 60));
    
    if (diffMinutes < 1) return '刚刚';
    if (diffMinutes < 60) return `${diffMinutes}分钟前`;
    if (diffHours < 24) return `${diffHours}小时前`;
    if (diffDays < 7) return `${diffDays}天前`;
    
    return d.toLocaleDateString('zh-CN', {
        year: 'numeric',
        month: 'short',
        day: 'numeric'
    });
};

// 添加主题切换功能
window.toggleTheme = function() {
    const currentTheme = document.documentElement.getAttribute('data-theme');
    const newTheme = currentTheme === 'dark' ? 'light' : 'dark';
    document.documentElement.setAttribute('data-theme', newTheme);
    
    // 保存到localStorage
    localStorage.setItem('theme', newTheme);
    
    return newTheme;
};

// 初始化主题
(function initTheme() {
    const savedTheme = localStorage.getItem('theme');
    const prefersDark = window.matchMedia('(prefers-color-scheme: dark)').matches;
    
    const theme = savedTheme || (prefersDark ? 'dark' : 'light');
    document.documentElement.setAttribute('data-theme', theme);
})();

// 添加性能监控
window.monitorPerformance = function() {
    if ('performance' in window) {
        const perfData = window.performance.getEntriesByType('navigation')[0];
        if (perfData) {
            console.log('📊 性能数据:', {
                页面加载时间: `${perfData.loadEventEnd - perfData.loadEventStart}ms`,
                DOM解析时间: `${perfData.domComplete - perfData.domInteractive}ms`,
                资源加载时间: `${perfData.loadEventEnd - perfData.responseEnd}ms`
            });
        }
    }
};

// 添加错误监控
window.addEventListener('error', function(event) {
    console.error('❌ 页面错误:', {
        错误信息: event.message,
        错误文件: event.filename,
        错误行号: event.lineno,
        错误列号: event.colno
    });
    
    // 可以在这里添加错误上报逻辑
});

// 添加离线检测
window.addEventListener('offline', function() {
    const radar = window.douyinRadar;
    if (radar) {
        radar.showToast('网络连接已断开，部分功能可能受限', 'warning');
    }
});

window.addEventListener('online', function() {
    const radar = window.douyinRadar;
    if (radar) {
        radar.showToast('网络连接已恢复', 'success');
    }
});

// 添加页面可见性检测
document.addEventListener('visibilitychange', function() {
    const radar = window.douyinRadar;
    if (document.visibilityState === 'visible' && radar) {
        // 页面重新可见时刷新数据
        radar.refreshData();
    }
});

// 添加服务工作者注册（PWA支持）
if ('serviceWorker' in navigator) {
    window.addEventListener('load', function() {
        navigator.serviceWorker.register('/service-worker.js').then(function(registration) {
            console.log('✅ ServiceWorker 注册成功:', registration.scope);
        }).catch(function(error) {
            console.log('❌ ServiceWorker 注册失败:', error);
        });
    });
}

// 添加安装到主屏幕提示
let deferredPrompt;
window.addEventListener('beforeinstallprompt', (e) => {
    // 阻止默认提示
    e.preventDefault();
    // 保存事件以便后续使用
    deferredPrompt = e;
    
    // 可以在这里显示自定义的安装提示
    console.log('📱 可以安装到主屏幕');
    
    // 显示安装按钮示例
    // const installBtn = document.createElement('button');
    // installBtn.textContent = '安装应用';
    // installBtn.addEventListener('click', () => {
    //     deferredPrompt.prompt();
    //     deferredPrompt.userChoice.then((choiceResult) => {
    //         if (choiceResult.outcome === 'accepted') {
    //             console.log('用户接受了安装提示');
    //         }
    //         deferredPrompt = null;
    //     });
    // });
    // document.body.appendChild(installBtn);
});

// 初始化应用
document.addEventListener('DOMContentLoaded', function() {
    console.log('🎬 页面加载完成，初始化抖音热点雷达...');
    
    // 创建雷达实例
    window.douyinRadar = new DouyinHotRadar();
    
    // 监控性能
    window.monitorPerformance();
    
    // 添加自动刷新（每5分钟检查一次）
    setInterval(() => {
        if (window.douyinRadar && document.visibilityState === 'visible') {
            window.douyinRadar.refreshData();
        }
    }, 5 * 60 * 1000);
    
    // 添加页面卸载前的清理
    window.addEventListener('beforeunload', function() {
        console.log('👋 页面即将卸载，清理资源...');
        // 可以在这里添加清理逻辑
    });
    
    console.log('🎉 抖音热点雷达启动完成！');
});

// 添加键盘快捷键说明
document.addEventListener('keydown', function(e) {
    // 按?显示快捷键帮助
    if (e.key === '?' && !e.ctrlKey && !e.altKey && !e.metaKey) {
        e.preventDefault();
        const radar = window.douyinRadar;
        if (radar) {
            radar.showToast('快捷键: Ctrl+F搜索, F5刷新, ESC关闭弹窗', 'info');
        }
    }
});

// 添加滚动到顶部按钮
(function addScrollToTop() {
    const scrollBtn = document.createElement('button');
    scrollBtn.innerHTML = '<i class="fas fa-chevron-up"></i>';
    scrollBtn.className = 'scroll-to-top';
    scrollBtn.style.cssText = `
        position: fixed;
        bottom: 20px;
        right: 20px;
        width: 40px;
        height: 40px;
        background: var(--gradient-primary);
        color: white;
        border: none;
        border-radius: 50%;
        cursor: pointer;
        display: none;
        align-items: center;
        justify-content: center;
        font-size: 1.25rem;
        box-shadow: var(--shadow-lg);
        z-index: 1000;
        transition: all 0.3s ease;
    `;
    
    scrollBtn.addEventListener('click', function() {
        window.scrollTo({ top: 0, behavior: 'smooth' });
    });
    
    window.addEventListener('scroll', function() {
        if (window.scrollY > 300) {
            scrollBtn.style.display = 'flex';
        } else {
            scrollBtn.style.display = 'none';
        }
    });
    
    document.body.appendChild(scrollBtn);
})();

// 添加页面加载进度条
(function addLoadingProgress() {
    const progressBar = document.createElement('div');
    progressBar.className = 'page-load-progress';
    progressBar.style.cssText = `
        position: fixed;
        top: 0;
        left: 0;
        width: 100%;
        height: 3px;
        background: var(--gradient-primary);
        transform-origin: 0 50%;
        transform: scaleX(0);
        transition: transform 0.3s ease;
        z-index: 9999;
    `;
    
    document.body.appendChild(progressBar);
    
    let progress = 0;
    const interval = setInterval(() => {
        progress += 0.1;
        progressBar.style.transform = `scaleX(${progress})`;
        
        if (progress >= 1) {
            clearInterval(interval);
            setTimeout(() => {
                progressBar.style.opacity = '0';
                setTimeout(() => {
                    progressBar.remove();
                }, 300);
            }, 300);
        }
    }, 50);
})();

// 导出全局对象
if (typeof module !== 'undefined' && module.exports) {
    module.exports = DouyinHotRadar;
}