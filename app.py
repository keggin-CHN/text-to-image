from flask import Flask, render_template, request, jsonify, session, redirect, url_for
import requests
import json
import os
from datetime import datetime
import base64
import hashlib

app = Flask(__name__)
app.secret_key = 'imagen3_web_secret_key_2025'  # 请修改为你自己的密钥

# 配置 - 这些将在部署时由脚本替换
GEMINI_API_KEY = "YOUR_GEMINI_API_KEY"  # 将被部署脚本替换
BASE_URL = "YOUR_BASE_URL"  # 将被部署脚本替换
ADMIN_PASSWORD = "YOUR_ADMIN_PASSWORD"  # 将被部署脚本替换
PORT = 29797  # 将被部署脚本替换

# 计算密码哈希
ADMIN_PASSWORD_HASH = hashlib.sha256(ADMIN_PASSWORD.encode()).hexdigest()

class Imagen3Service:
    def __init__(self):
        self.gemini_api_key = GEMINI_API_KEY
        self.base_url = BASE_URL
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
    # 创建必要的目录
    os.makedirs("static/images", exist_ok=True)
    os.makedirs("templates", exist_ok=True)
    
    print(f"🚀 Imagen3 Web服务启动中...")
    print(f"📊 端口: {PORT}")
    print(f"🔐 管理员密码: {ADMIN_PASSWORD}")
    print(f"🌐 访问地址: http://localhost:{PORT}")
    
    app.run(host='0.0.0.0', port=PORT, debug=False)
