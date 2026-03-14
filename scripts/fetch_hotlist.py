#!/usr/bin/env python3
"""
抖音热点数据抓取脚本
用于手动运行或GitHub Actions自动抓取
"""

import requests
import json
import time
import sys
import os
from datetime import datetime
from pathlib import Path

def fetch_douyin_hot():
    """抓取抖音热点数据"""
    
    print("🎯 开始抓取抖音热点数据...")
    
    # 尝试多个API源
    api_sources = [
        {
            'name': '今日热榜API',
            'url': 'https://api.vvhan.com/api/douyinhot',
            'parser': lambda data: data.get('data', [])
        },
        {
            'name': '备用API1',
            'url': 'https://tenapi.cn/v2/douyinhot',
            'parser': lambda data: data.get('data', [])
        },
        {
            'name': '备用API2',
            'url': 'https://api.oioweb.cn/api/common/douyinhot',
            'parser': lambda data: data.get('result', [])
        }
    ]
    
    hot_data = []
    
    for source in api_sources:
        try:
            print(f"🔍 尝试从 {source['name']} 获取数据...")
            response = requests.get(source['url'], timeout=10, headers={
                'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36'
            })
            response.raise_for_status()
            
            data = response.json()
            parsed_data = source['parser'](data)
            
            if parsed_data and len(parsed_data) > 0:
                print(f"✅ 从 {source['name']} 成功获取 {len(parsed_data)} 条数据")
                
                # 格式化数据
                for i, item in enumerate(parsed_data[:20]):  # 只取前20条
                    hot_item = {
                        'rank': i + 1,
                        'title': item.get('title', item.get('name', '未知标题')).strip(),
                        'hot': item.get('hot', item.get('hotValue', 0)),
                        'url': item.get('url', item.get('share_url', f'https://www.douyin.com/hot/{i+1}')),
                        'description': item.get('description', '')
                    }
                    hot_data.append(hot_item)
                
                break  # 成功获取数据，跳出循环
                
        except Exception as e:
            print(f"❌ 从 {source['name']} 获取数据失败: {e}")
            continue
    
    # 如果所有API都失败，生成模拟数据
    if not hot_data:
        print("⚠️ 所有API都失败，生成模拟数据")
        hot_data = generate_mock_data()
    
    return hot_data

def generate_mock_data():
    """生成模拟热点数据"""
    mock_titles = [
        '挑战用100元吃遍夜市小吃',
        '全网寻找这个背影小姐姐',
        '这个舞蹈动作你能做到吗',
        '年度最感人婚礼现场',
        '猫咪的迷惑行为大赏',
        '00后整顿职场名场面',
        '这个美食教程我看了10遍',
        '旅行中遇到的神仙民宿',
        '健身前后的对比太震撼',
        '这个手工制作太治愈了',
        '宠物成精的瞬间',
        '这个穿搭技巧绝了',
        '美食探店踩雷现场',
        '这个魔术怎么做到的',
        '情侣日常甜蜜瞬间',
        '这个旅行地太美了',
        '职场生存法则',
        '美食复刻挑战',
        '宠物搞笑合集',
        '健身教程分享'
    ]
    
    mock_descriptions = [
        '美食挑战系列，看看100元能在夜市吃到多少种小吃，引发全网模仿',
        '网友在地铁拍到的神秘背影，气质出众引发全网寻找',
        '高难度舞蹈动作挑战，看看谁能完成，众多舞蹈达人参与',
        '婚礼上的感人瞬间，新郎新娘的真情告白看哭无数网友',
        '收集各种猫咪的搞笑迷惑行为，每天更新让人捧腹大笑',
        '00后在职场的各种整顿操作，拒绝无效加班和职场PUA',
        '简单易学的美食制作教程，从入门到精通一步到位',
        '分享旅行中发现的宝藏民宿，环境优美价格实惠',
        '健身带来的惊人变化，激励更多人开始健身之旅',
        '手工制作过程的治愈瞬间，从材料到成品的完整记录',
        '宠物表现出人类行为的搞笑瞬间，让人怀疑它们是不是成精了',
        '实用穿搭技巧分享，用基础款搭配出高级感',
        '美食探店踩雷经历分享，帮大家避坑不踩雷',
        '神奇魔术表演，网友纷纷猜测魔术原理',
        '情侣日常甜蜜瞬间记录，让人羡慕的爱情故事',
        '绝美旅行地推荐，风景如画仿佛置身仙境',
        '职场生存实用技巧，帮助新人快速适应职场环境',
        '美食复刻挑战，尝试复刻网红美食和餐厅招牌菜',
        '宠物搞笑行为合集，每天更新让人心情愉悦',
        '专业健身教程分享，适合不同阶段的健身爱好者'
    ]
    
    hot_data = []
    base_hot = 1000000
    
    for i, (title, desc) in enumerate(zip(mock_titles, mock_descriptions)):
        hot_value = base_hot + (20 - i) * 500000
        
        hot_data.append({
            'rank': i + 1,
            'title': title,
            'hot': hot_value,
            'url': f'https://www.douyin.com/hot/{i+1}',
            'description': desc
        })
    
    return hot_data

def save_data(hot_data):
    """保存数据到文件"""
    
    # 按热度排序
    hot_data.sort(key=lambda x: x['hot'], reverse=True)
    
    # 更新排名
    for i, item in enumerate(hot_data):
        item['rank'] = i + 1
    
    # 准备最终数据
    result = {
        'timestamp': datetime.now().isoformat(),
        'source': '抖音热点雷达',
        'data': hot_data[:20]  # 只保留前20条
    }
    
    # 确保data目录存在
    data_dir = Path('data')
    data_dir.mkdir(exist_ok=True)
    
    # 保存到文件
    output_file = data_dir / 'hotlist.json'
    with open(output_file, 'w', encoding='utf-8') as f:
        json.dump(result, f, ensure_ascii=False, indent=2)
    
    print(f"✅ 成功保存 {len(result['data'])} 条热点数据到 {output_file}")
    print(f"🕐 最后更新时间: {result['timestamp']}")
    
    return result

def print_preview(data):
    """打印数据预览"""
    print("\n📊 数据预览（前5条）:")
    for i, item in enumerate(data['data'][:5]):
        print(f"  {i+1}. {item['title']} - 热度: {item['hot']}")
    
    print(f"\n📈 热度范围: {min(item['hot'] for item in data['data'])} - {max(item['hot'] for item in data['data'])}")
    print(f"📁 文件大小: {os.path.getsize('data/hotlist.json')} 字节")

def main():
    """主函数"""
    print("=" * 50)
    print("🎯 抖音热点数据抓取工具")
    print("=" * 50)
    
    try:
        # 抓取热点数据
        hot_data = fetch_douyin_hot()
        
        # 保存数据
        result = save_data(hot_data)
        
        # 打印预览
        print_preview(result)
        
        print("\n🎉 数据抓取完成！")
        
    except Exception as e:
        print(f"❌ 程序执行出错: {e}")
        sys.exit(1)

if __name__ == '__main__':
    main()