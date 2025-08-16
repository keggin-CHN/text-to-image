#!/bin/bash
set -e  # 遇到错误立即退出

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 日志函数
log_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

log_step() {
    echo -e "\n${BLUE}=== $1 ===${NC}"
}

# 显示欢迎信息
show_welcome() {
    echo -e "${BLUE}"
    echo "======================================================="
    echo "🎨 Imagen3 Web Service 一键部署脚本"
    echo "======================================================="
    echo "本脚本将自动部署基于Google Imagen3的Web图像生成服务"
    echo "支持密码保护、多种图像比例、历史记录等功能"
    echo "======================================================="
    echo -e "${NC}"
}

# 检查系统环境
check_system() {
    log_step "检查系统环境"
    
    # 检查Python3
    if ! command -v python3 &> /dev/null; then
        log_error "Python3 未安装，请先安装Python3"
        exit 1
    fi
    
    python_version=$(python3 --version 2>&1 | cut -d' ' -f2)
    log_info "Python版本: $python_version"
    
    # 检查pip
    if ! command -v pip3 &> /dev/null; then
        log_error "pip3 未安装，请先安装pip3"
        exit 1
    fi
    
    log_info "系统环境检查完成"
}

# 获取用户配置
get_user_config() {
    log_step "配置服务参数"
    
    # API密钥
    echo -n "请输入Gemini API密钥: "
    read -s GEMINI_API_KEY
    echo
    
    if [ -z "$GEMINI_API_KEY" ]; then
        log_error "API密钥不能为空"
        exit 1
    fi
    
    # Base URL
    echo -n "请输入API Base URL (默认: https://generativelanguage.googleapis.com): "
    read BASE_URL
    if [ -z "$BASE_URL" ]; then
        BASE_URL="https://generativelanguage.googleapis.com"
    fi
    
    # 端口
    echo -n "请输入服务端口 (默认: 29797): "
    read PORT
    if [ -z "$PORT" ]; then
        PORT="29797"
    fi
    
    # 访问密码
    echo -n "请设置访问密码 (默认: imagen2025): "
    read -s ACCESS_PASSWORD
    echo
    if [ -z "$ACCESS_PASSWORD" ]; then
        ACCESS_PASSWORD="imagen2025"
    fi
    
    log_info "配置收集完成"
}

# 创建项目目录
create_project_structure() {
    log_step "创建项目结构"
    
    PROJECT_DIR="$HOME/imagen3_web"
    
    # 如果目录存在，询问是否覆盖
    if [ -d "$PROJECT_DIR" ]; then
        echo -n "项目目录已存在，是否覆盖? (y/N): "
        read -r response
        if [[ "$response" =~ ^[Yy]$ ]]; then
            log_warn "删除现有项目目录"
            rm -rf "$PROJECT_DIR"
        else
            log_error "部署取消"
            exit 1
        fi
    fi
    
    # 创建目录结构
    mkdir -p "$PROJECT_DIR"/{templates,static/images,logs}
    cd "$PROJECT_DIR"
    
    log_info "项目目录创建完成: $PROJECT_DIR"
}

# 创建虚拟环境
create_virtual_env() {
    log_step "创建Python虚拟环境"
    
    # 创建虚拟环境
    python3 -m venv venv
    
    # 激活虚拟环境
    source venv/bin/activate
    
    # 升级pip
    pip install --upgrade pip
    
    log_info "虚拟环境创建完成"
}

# 安装依赖
install_dependencies() {
    log_step "安装项目依赖"
    
    # 确保在虚拟环境中
    source venv/bin/activate
    
    # 创建requirements.txt
    cat > requirements.txt << 'EOF'
Flask==2.3.3
requests==2.31.0
Werkzeug==2.3.7
gunicorn==21.2.0
EOF
    
    # 安装依赖
    pip install -r requirements.txt
    
    log_info "依赖安装完成"
}

# 创建主应用文件
create_main_app() {
    log_step "创建主应用文件"
    
    cat > app.py << EOF
from flask import Flask, render_template, request, jsonify, session, redirect, url_for
import requests
import json
import os
from datetime import datetime
import base64
import hashlib

app = Flask(__name__)
app.secret_key = 'imagen3_web_secret_key_$(date +%s)'

# 配置 - 部署时自动填入
ADMIN_PASSWORD = "$ACCESS_PASSWORD"
ADMIN_PASSWORD_HASH = hashlib.sha256(ADMIN_PASSWORD.encode()).hexdigest()

class Imagen3Service:
    def __init__(self):
        self.gemini_api_key = "$GEMINI_API_KEY"
        self.base_url = "$BASE_URL"
        self.api_url = f"{self.base_url}/v1beta/models/imagen-3.0-generate-001:predict"
        
    def generate_image(self, prompt, aspect_ratio="1:1"):
        """调用Gemini API生成图像"""
        headers = {
            "Content-Type": "application/json"
        }
        
        payload = {
            "instances": [{"prompt": prompt}],
            "parameters": {
                "sampleCount": 1,
                "aspectRatio": aspect_ratio
            }
        }
        
        url = f"{self.api_url}?key={self.gemini_api_key}"
        
        try:
            response = requests.post(url, headers=headers, json=payload, timeout=60)
            response.raise_for_status()
            
            result = response.json()
            if 'predictions' in result and result['predictions']:
                # 解码base64图像
                image_data = base64.b64decode(result['predictions'][0]['bytesBase64Encoded'])
                
                # 保存图像
                timestamp = datetime.now().strftime("%Y%m%d_%H%M%S")
                filename = f"imagen3_{timestamp}.png"
                filepath = os.path.join("static/images", filename)
                
                os.makedirs("static/images", exist_ok=True)
                with open(filepath, 'wb') as f:
                    f.write(image_data)
                
                return {"success": True, "image_path": filepath, "filename": filename}
            else:
                return {"success": False, "error": "No image generated"}
                
        except Exception as e:
            return {"success": False, "error": str(e)}

# 创建服务实例
imagen_service = Imagen3Service()

def check_auth():
    """检查用户是否已登录"""
    return session.get('authenticated', False)

@app.route('/login', methods=['GET', 'POST'])
def login():
    """登录页面"""
    if request.method == 'POST':
        password = request.form.get('password', '')
        password_hash = hashlib.sha256(password.encode()).hexdigest()
        
        if password_hash == ADMIN_PASSWORD_HASH:
            session['authenticated'] = True
            return redirect(url_for('index'))
        else:
            return render_template('login.html', error="密码错误")
    
    return render_template('login.html')

@app.route('/logout')
def logout():
    """退出登录"""
    session.pop('authenticated', None)
    return redirect(url_for('login'))

@app.route('/')
def index():
    """主页"""
    if not check_auth():
        return redirect(url_for('login'))
    return render_template('index.html')

@app.route('/generate', methods=['POST'])
def generate():
    """生成图像API"""
    if not check_auth():
        return jsonify({"success": False, "error": "未授权访问"})
        
    data = request.json
    prompt = data.get('prompt', '')
    aspect_ratio = data.get('aspect_ratio', '1:1')
    
    if not prompt:
        return jsonify({"success": False, "error": "请输入图像描述"})
    
    result = imagen_service.generate_image(prompt, aspect_ratio)
    return jsonify(result)

@app.route('/images')
def list_images():
    """列出所有生成的图像"""
    if not check_auth():
        return jsonify([])
        
    images_dir = "static/images"
    if not os.path.exists(images_dir):
        return jsonify([])
    
    images = []
    for filename in os.listdir(images_dir):
        if filename.lower().endswith(('.png', '.jpg', '.jpeg')):
            images.append({
                "filename": filename,
                "path": f"/static/images/{filename}",
                "created": datetime.fromtimestamp(
                    os.path.getctime(os.path.join(images_dir, filename))
                ).strftime("%Y-%m-%d %H:%M:%S")
            })
    
    images.sort(key=lambda x: x['created'], reverse=True)
    return jsonify(images)

if __name__ == '__main__':
    os.makedirs("static/images", exist_ok=True)
    os.makedirs("templates", exist_ok=True)
    print(f"管理员密码: {ADMIN_PASSWORD}")
    print(f"访问地址: http://0.0.0.0:$PORT")
    app.run(host='0.0.0.0', port=$PORT, debug=False)
EOF

    log_info "主应用文件创建完成"
}

# 创建HTML模板
create_templates() {
    log_step "创建HTML模板"
    
    # 登录页面
    cat > templates/login.html << 'EOF'
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>登录 - Imagen3 图像生成服务</title>
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
        }
        .login-container {
            background: white;
            padding: 40px;
            border-radius: 20px;
            box-shadow: 0 20px 40px rgba(0,0,0,0.1);
            width: 400px;
            text-align: center;
        }
        .login-container h1 {
            color: #333;
            margin-bottom: 10px;
            font-size: 2em;
        }
        .login-container p {
            color: #666;
            margin-bottom: 30px;
        }
        .form-group {
            margin-bottom: 20px;
            text-align: left;
        }
        label {
            display: block;
            margin-bottom: 8px;
            font-weight: 600;
            color: #333;
        }
        input[type="password"] {
            width: 100%;
            padding: 15px;
            border: 2px solid #e9ecef;
            border-radius: 10px;
            font-size: 16px;
            transition: border-color 0.3s;
        }
        input[type="password"]:focus {
            outline: none;
            border-color: #667eea;
        }
        .login-btn {
            width: 100%;
            padding: 15px;
            background: linear-gradient(135deg, #667eea, #764ba2);
            color: white;
            border: none;
            border-radius: 10px;
            font-size: 18px;
            font-weight: 600;
            cursor: pointer;
            transition: transform 0.2s;
        }
        .login-btn:hover {
            transform: translateY(-2px);
        }
        .error {
            color: #ff6b6b;
            background: #ffe0e0;
            padding: 10px;
            border-radius: 5px;
            margin-bottom: 20px;
        }
        .footer {
            margin-top: 20px;
            color: #666;
            font-size: 14px;
        }
    </style>
</head>
<body>
    <div class="login-container">
        <h1>🔐 安全验证</h1>
        <p>请输入密码访问Imagen3图像生成服务</p>
        
        {% if error %}
        <div class="error">{{ error }}</div>
        {% endif %}
        
        <form method="POST">
            <div class="form-group">
                <label for="password">访问密码</label>
                <input type="password" id="password" name="password" placeholder="请输入密码" required>
            </div>
            
            <button type="submit" class="login-btn">🚀 登录</button>
        </form>
        
        <div class="footer">
            <p>Imagen3 AI Image Generation Service</p>
        </div>
    </div>
    
    <script>
        document.getElementById('password').focus();
        document.getElementById('password').addEventListener('keypress', function(e) {
            if (e.key === 'Enter') {
                e.target.form.submit();
            }
        });
    </script>
</body>
</html>
EOF
    
    # 主页面
    cat > templates/index.html << 'EOF'
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Imagen3 图像生成服务</title>
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            min-height: 100vh;
            padding: 20px;
        }
        .container {
            max-width: 1200px;
            margin: 0 auto;
            background: white;
            border-radius: 20px;
            box-shadow: 0 20px 40px rgba(0,0,0,0.1);
            overflow: hidden;
        }
        .header {
            background: linear-gradient(135deg, #ff6b6b, #ee5a24);
            color: white;
            padding: 30px;
            text-align: center;
            position: relative;
        }
        .header h1 { font-size: 2.5em; margin-bottom: 10px; }
        .header p { font-size: 1.2em; opacity: 0.9; }
        .logout-btn {
            position: absolute;
            top: 20px;
            right: 20px;
            background: rgba(255,255,255,0.2);
            color: white;
            border: none;
            padding: 8px 16px;
            border-radius: 20px;
            cursor: pointer;
            text-decoration: none;
        }
        .logout-btn:hover { background: rgba(255,255,255,0.3); }
        .main-content {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 30px;
            padding: 30px;
        }
        .input-section {
            background: #f8f9fa;
            padding: 30px;
            border-radius: 15px;
        }
        .input-group { margin-bottom: 20px; }
        label {
            display: block;
            margin-bottom: 8px;
            font-weight: 600;
            color: #333;
        }
        textarea, select {
            width: 100%;
            padding: 15px;
            border: 2px solid #e9ecef;
            border-radius: 10px;
            font-size: 16px;
            transition: border-color 0.3s;
        }
        textarea:focus, select:focus {
            outline: none;
            border-color: #667eea;
        }
        textarea { resize: vertical; min-height: 120px; }
        .generate-btn {
            width: 100%;
            padding: 15px;
            background: linear-gradient(135deg, #667eea, #764ba2);
            color: white;
            border: none;
            border-radius: 10px;
            font-size: 18px;
            font-weight: 600;
            cursor: pointer;
            transition: transform 0.2s;
        }
        .generate-btn:hover { transform: translateY(-2px); }
        .generate-btn:disabled { opacity: 0.6; cursor: not-allowed; transform: none; }
        .result-section { text-align: center; }
        .loading { display: none; color: #667eea; font-size: 18px; margin: 20px 0; }
        .spinner {
            border: 4px solid #f3f3f3;
            border-top: 4px solid #667eea;
            border-radius: 50%;
            width: 50px;
            height: 50px;
            animation: spin 1s linear infinite;
            margin: 20px auto;
        }
        @keyframes spin {
            0% { transform: rotate(0deg); }
            100% { transform: rotate(360deg); }
        }
        .result-image {
            max-width: 100%;
            border-radius: 15px;
            box-shadow: 0 10px 30px rgba(0,0,0,0.2);
            margin: 20px 0;
        }
        .image-gallery { grid-column: 1 / -1; margin-top: 30px; }
        .gallery-title {
            font-size: 1.8em;
            margin-bottom: 20px;
            text-align: center;
            color: #333;
        }
        .gallery-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
            gap: 20px;
        }
        .gallery-item {
            background: #f8f9fa;
            border-radius: 15px;
            overflow: hidden;
            box-shadow: 0 5px 15px rgba(0,0,0,0.1);
            transition: transform 0.3s;
        }
        .gallery-item:hover { transform: translateY(-5px); }
        .gallery-item img { width: 100%; height: 200px; object-fit: cover; }
        .gallery-item-info { padding: 15px; }
        .error {
            color: #ff6b6b;
            background: #ffe0e0;
            padding: 15px;
            border-radius: 10px;
            margin: 20px 0;
        }
        @media (max-width: 768px) {
            .main-content { grid-template-columns: 1fr; }
            .header h1 { font-size: 2em; }
        }
    </style>
</head>
<body>
    <div class="container">
        <div class="header">
            <h1>🎨 Imagen3 图像生成服务</h1>
            <p>基于Google Imagen3的AI图像生成工具</p>
            <a href="/logout" class="logout-btn">🚪 退出</a>
        </div>
        
        <div class="main-content">
            <div class="input-section">
                <h2>生成图像</h2>
                
                <div class="input-group">
                    <label for="prompt">图像描述 (建议使用英文)</label>
                    <textarea id="prompt" placeholder="例如: A beautiful sunset over mountains, photorealistic quality"></textarea>
                </div>
                
                <div class="input-group">
                    <label for="aspect-ratio">宽高比</label>
                    <select id="aspect-ratio">
                        <option value="1:1">1:1 (正方形)</option>
                        <option value="4:3">4:3 (全屏)</option>
                        <option value="3:4">3:4 (竖屏全屏)</option>
                        <option value="16:9">16:9 (宽屏)</option>
                        <option value="9:16">9:16 (竖屏)</option>
                    </select>
                </div>
                
                <button class="generate-btn" onclick="generateImage()">🚀 生成图像</button>
            </div>
            
            <div class="result-section">
                <h2>生成结果</h2>
                <div class="loading" id="loading">
                    <div class="spinner"></div>
                    <p>正在生成图像，请稍候...</p>
                </div>
                <div id="result"></div>
            </div>
            
            <div class="image-gallery">
                <h2 class="gallery-title">📸 历史生成记录</h2>
                <div class="gallery-grid" id="gallery"></div>
            </div>
        </div>
    </div>

    <script>
        async function generateImage() {
            const prompt = document.getElementById('prompt').value.trim();
            const aspectRatio = document.getElementById('aspect-ratio').value;
            const resultDiv = document.getElementById('result');
            const loadingDiv = document.getElementById('loading');
            const generateBtn = document.querySelector('.generate-btn');
            
            if (!prompt) {
                resultDiv.innerHTML = '<div class="error">请输入图像描述</div>';
                return;
            }
            
            loadingDiv.style.display = 'block';
            resultDiv.innerHTML = '';
            generateBtn.disabled = true;
            generateBtn.textContent = '生成中...';
            
            try {
                const response = await fetch('/generate', {
                    method: 'POST',
                    headers: { 'Content-Type': 'application/json' },
                    body: JSON.stringify({ prompt: prompt, aspect_ratio: aspectRatio })
                });
                
                const data = await response.json();
                
                if (data.success) {
                    resultDiv.innerHTML = `
                        <div>
                            <h3>✅ 生成成功！</h3>
                            <img src="/${data.image_path}" alt="生成的图像" class="result-image">
                            <p><strong>提示词:</strong> ${prompt}</p>
                            <p><strong>宽高比:</strong> ${aspectRatio}</p>
                        </div>
                    `;
                    loadGallery();
                } else {
                    resultDiv.innerHTML = `<div class="error">❌ 生成失败: ${data.error}</div>`;
                }
            } catch (error) {
                resultDiv.innerHTML = `<div class="error">❌ 请求失败: ${error.message}</div>`;
            } finally {
                loadingDiv.style.display = 'none';
                generateBtn.disabled = false;
                generateBtn.textContent = '🚀 生成图像';
            }
        }
        
        async function loadGallery() {
            try {
                const response = await fetch('/images');
                const images = await response.json();
                const galleryDiv = document.getElementById('gallery');
                
                if (images.length === 0) {
                    galleryDiv.innerHTML = '<p style="text-align: center; color: #666;">暂无生成记录</p>';
                    return;
                }
                
                galleryDiv.innerHTML = images.map(img => `
                    <div class="gallery-item">
                        <img src="${img.path}" alt="生成的图像">
                        <div class="gallery-item-info">
                            <p><strong>文件名:</strong> ${img.filename}</p>
                            <p><strong>创建时间:</strong> ${img.created}</p>
                        </div>
                    </div>
                `).join('');
            } catch (error) {
                console.error('加载图库失败:', error);
            }
        }
        
        document.addEventListener('DOMContentLoaded', loadGallery);
        document.getElementById('prompt').addEventListener('keypress', function(e) {
            if (e.key === 'Enter' && !e.shiftKey) {
                e.preventDefault();
                generateImage();
            }
        });
    </script>
</body>
</html>
EOF

    log_info "HTML模板创建完成"
}

# 创建管理脚本
create_management_scripts() {
    log_step "创建管理脚本"
    
    # 启动脚本
    cat > start.sh << EOF
#!/bin/bash
cd "\$(dirname "\$0")"
source venv/bin/activate

SERVER_IP=\$(hostname -I 2>/dev/null | awk '{print \$1}' || ifconfig 2>/dev/null | grep 'inet ' | grep -v 127.0.0.1 | head -1 | awk '{print \$2}')
HOSTNAME=\$(hostname)

echo "启动Imagen3 Web服务..."
nohup python3 app.py > logs/app.log 2>&1 &
echo \$! > app.pid

echo "================================"
echo "🎨 Imagen3 Web服务启动成功!"
echo "================================"
echo "PID: \$(cat app.pid)"
echo "端口: $PORT"
echo "密码: $ACCESS_PASSWORD"
echo "日志文件: logs/app.log"
echo ""
echo "访问地址:"
echo "  本地访问: http://127.0.0.1:$PORT"
if [ ! -z "\$SERVER_IP" ]; then
    echo "  内网访问: http://\$SERVER_IP:$PORT"
fi
echo "  主机名访问: http://\$HOSTNAME:$PORT"
echo "================================"
EOF
    
    # 停止脚本
    cat > stop.sh << 'EOF'
#!/bin/bash
cd "$(dirname "$0")"

if [ -f app.pid ]; then
    PID=$(cat app.pid)
    kill $PID 2>/dev/null
    rm app.pid
    echo "✅ Web服务已停止 (PID: $PID)"
else
    echo "⚠️  PID文件不存在，尝试强制停止..."
    pkill -f "python3 app.py"
    echo "已尝试强制停止Web服务"
fi
EOF
    
    # 状态检查脚本
    cat > status.sh << EOF
#!/bin/bash
cd "\$(dirname "\$0")"

if [ -f app.pid ]; then
    PID=\$(cat app.pid)
    if ps -p \$PID > /dev/null 2>&1; then
        echo "✅ Web服务正在运行 (PID: \$PID)"
        echo "端口状态:"
        netstat -ln 2>/dev/null | grep $PORT || ss -ln 2>/dev/null | grep $PORT
        echo ""
        echo "最近日志:"
        tail -5 logs/app.log 2>/dev/null || echo "暂无日志"
    else
        echo "❌ Web服务未运行 (存在无效PID文件)"
        rm app.pid
    fi
else
    echo "❌ Web服务未运行"
fi
EOF
    
    # 重启脚本
    cat > restart.sh << 'EOF'
#!/bin/bash
cd "$(dirname "$0")"

echo "🔄 重启Web服务..."
./stop.sh
sleep 2
./start.sh
EOF
    
    # 查看日志脚本
    cat > logs.sh << 'EOF'
#!/bin/bash
cd "$(dirname "$0")"

if [ -f logs/app.log ]; then
    echo "📋 实时查看日志 (按Ctrl+C退出):"
    echo "======================================"
    tail -f logs/app.log
else
    echo "❌ 日志文件不存在"
fi
EOF
    
    # 卸载脚本
    cat > uninstall.sh << 'EOF'
#!/bin/bash
cd "$(dirname "$0")"

echo "⚠️  警告: 此操作将完全删除Imagen3 Web服务!"
echo "包括所有生成的图像、配置文件和项目代码"
echo ""
read -p "确定要继续吗? (输入 'YES' 确认): " confirm

if [ "$confirm" != "YES" ]; then
    echo "❌ 取消卸载操作"
    exit 0
fi

echo "🗑️  开始卸载..."

# 停止服务
./stop.sh 2>/dev/null || true

# 删除整个项目目录
cd ..
rm -rf "$(basename "$(pwd)")"

echo "✅ 卸载完成!"
EOF
    
    # 设置执行权限
    chmod +x *.sh
    
    log_info "管理脚本创建完成"
}

# 测试API连接
test_api_connection() {
    log_step "测试API连接"
    
    source venv/bin/activate
    
    python3 << EOF
import requests
import json

api_key = "$GEMINI_API_KEY"
base_url = "$BASE_URL"
api_url = f"{base_url}/v1beta/models/imagen-3.0-generate-001:predict"

payload = {
    "instances": [{"prompt": "A simple test image"}],
    "parameters": {
        "sampleCount": 1,
        "aspectRatio": "1:1"
    }
}

headers = {
    "Content-Type": "application/json"
}

url = f"{api_url}?key={api_key}"

try:
    print("正在测试API连接...")
    response = requests.post(url, headers=headers, json=payload, timeout=30)
    
    if response.status_code == 200:
        print("✅ API连接测试成功!")
    else:
        print(f"⚠️  API返回状态码: {response.status_code}")
        print(f"响应内容: {response.text[:200]}")
except Exception as e:
    print(f"❌ API连接测试失败: {e}")
    print("请检查API密钥和网络连接")
EOF
}

# 启动服务
start_service() {
    log_step "启动服务"
    
    ./start.sh
    
    # 等待服务启动
    sleep 3
    
    # 检查服务状态
    if [ -f app.pid ] && ps -p $(cat app.pid) > /dev/null 2>&1; then
        log_info "🎉 部署完成! 服务已成功启动"
        echo ""
        echo "🔗 快速访问链接:"
        echo "   http://$(hostname):$PORT"
        echo "   http://127.0.0.1:$PORT"
        echo ""
        echo "📝 管理命令:"
        echo "   启动服务: ./start.sh"
        echo "   停止服务: ./stop.sh"
        echo "   查看状态: ./status.sh"
        echo "   查看日志: ./logs.sh"
        echo "   重启服务: ./restart.sh"
        echo "   卸载服务: ./uninstall.sh"
    else
        log_error "服务启动失败，请查看日志: logs/app.log"
        exit 1
    fi
}

# 主函数
main() {
    show_welcome
    check_system
    get_user_config
    create_project_structure
    create_virtual_env
    install_dependencies
    create_main_app
    create_templates
    create_management_scripts
    test_api_connection
    start_service
}

# 运行主函数
main "$@"
