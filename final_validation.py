#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
最终项目验证脚本 - 确保所有文件准备就绪
"""

import os
import json

def check_success(msg):
    print(f"✅ {msg}")

def check_error(msg):
    print(f"❌ {msg}")

def main():
    print("🎨 Imagen3 Web Service - 最终验证")
    print("=" * 50)
    
    # 检查必要文件
    required_files = [
        "README.md",
        "requirements.txt", 
        "app_simple.py",
        "config.example.json",
        ".gitignore",
        "deploy.sh",
        "deploy.ps1",
        "templates/index.html",
        "templates/login.html",
        "logs/.gitkeep",
        "static/images/.gitkeep"
    ]
    
    print("\n📁 检查文件完整性:")
    all_good = True
    for file_path in required_files:
        if os.path.exists(file_path):
            check_success(file_path)
        else:
            check_error(f"缺少: {file_path}")
            all_good = False
    
    # 验证JSON配置
    print("\n📋 验证配置文件:")
    try:
        with open("config.example.json", 'r', encoding='utf-8') as f:
            config = json.load(f)
        check_success("config.example.json 格式正确")
    except Exception as e:
        check_error(f"config.example.json 错误: {e}")
        all_good = False
    
    # 验证Python语法
    print("\n🔧 验证Python代码:")
    try:
        with open("app_simple.py", 'r', encoding='utf-8') as f:
            compile(f.read(), "app_simple.py", 'exec')
        check_success("app_simple.py 语法正确")
    except Exception as e:
        check_error(f"app_simple.py 语法错误: {e}")
        all_good = False
    
    # 检查用户名
    print("\n👤 检查GitHub用户名:")
    with open("README.md", 'r', encoding='utf-8') as f:
        readme_content = f.read()
    
    if "keggin-CHN" in readme_content:
        check_success("GitHub用户名已正确设置为 keggin-CHN")
    else:
        check_error("GitHub用户名未正确设置")
        all_good = False
    
    print("\n" + "=" * 50)
    if all_good:
        print("🎉 项目验证完成！可以上传到GitHub！")
        print("\n📋 上传命令:")
        print("git init")
        print("git add .")
        print('git commit -m "Initial commit: Imagen3 Web Service with 哈基米 API"')
        print("git remote add origin https://github.com/keggin-CHN/imagen3-web-service.git")
        print("git push -u origin main")
        
        print("\n🚀 部署测试:")
        print("Linux: chmod +x deploy.sh && ./deploy.sh")
        print("Windows: .\\deploy.ps1")
    else:
        print("⚠️ 发现问题，请检查后重试")

if __name__ == "__main__":
    main()
