# 🎨 Imagen3 Web Service

基于Google Imagen3 API的Web图像生成服务，支持密码保护和一键部署到Linux服务器。通过哈基米API接口实现高质量图像生成。

> [English Version](README_EN.md) | 中文版本

## 🌟 特性

- 🎨 **美观的Web界面** - 现代化响应式设计
- 🔐 **密码保护** - 安全的访问控制
- 🚀 **一键部署** - 自动化部署脚本
- 📱 **多端适配** - 支持PC和移动设备
- 🖼️ **图片管理** - 历史记录和图片预览
- ⚙️ **灵活配置** - 支持自定义API端点和参数

## 📸 效果展示

- 支持多种宽高比：1:1、4:3、3:4、16:9、9:16
- 实时图像生成和预览
- 图片历史记录管理
- 安全的密码保护访问

## 🛠️ 技术栈

- **后端**: Python Flask
- **前端**: HTML5 + CSS3 + JavaScript
- **API**: Google Imagen3 API (通过哈基米)
- **部署**: 支持Linux服务器

## 📋 系统要求

- Python 3.7+
- 支持SSH的Linux服务器
- Google 哈基米 API密钥

## 🚀 快速开始

### 方法一：本地部署

1. **克隆项目**
```bash
git clone https://github.com/keggin-CHN/imagen3-web-service.git
cd imagen3-web-service
```

2. **安装依赖**
```bash
pip install -r requirements.txt
```

3. **配置环境**
```bash
# 编辑 app.py 中的配置
GEMINI_API_KEY = "your_api_key_here"
BASE_URL = "your_api_base_url"
ADMIN_PASSWORD = "your_password"
```

4. **启动服务**
```bash
python app.py
```

5. **访问服务**
打开浏览器访问 `http://localhost:29797`

### 方法二：远程服务器一键部署

1. **上传部署脚本**
```bash
scp deploy.sh your_user@your_server:~/
```

2. **运行部署脚本**
```bash
ssh your_user@your_server
chmod +x deploy.sh
./deploy.sh
```

3. **按提示输入配置**
- 哈基米 API密钥
- API基础URL
- 服务端口
- 访问密码

### 方法三：Windows本地一键部署

1. **下载项目到Windows**
```powershell
# 下载或克隆项目到本地
git clone https://github.com/your-username/imagen3-web-service.git
cd imagen3-web-service
```

2. **运行PowerShell部署脚本**
```powershell
# 以管理员身份运行PowerShell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
.\deploy.ps1
```

3. **按提示输入配置**
- 哈基米 API密钥
- API基础URL
- 服务端口（默认5000）
- 访问密码

4. **脚本自动完成**
- 检查Python环境
- 安装依赖包
- 配置服务
- 启动Web服务

## 📝 配置说明

### API配置

```python
# 哈基米 API配置
GEMINI_API_KEY = "your_gemini_api_key"
BASE_URL = "https://generativelanguage.googleapis.com"  # 或代理URL
```

### 密码配置

```python
# 访问密码 (建议使用强密码)
ADMIN_PASSWORD = "your_secure_password"
```

### 端口配置

```python
# 服务端口
PORT = 29797  # 可以修改为其他端口
```

## 🎯 使用方法

1. **访问服务** - 在浏览器中打开服务地址
2. **输入密码** - 使用配置的密码登录
3. **生成图像** - 输入英文描述，选择宽高比
4. **查看结果** - 实时预览生成的图像
5. **管理图片** - 查看历史生成记录

## 📚 API端点

### 生成图像
```http
POST /generate
Content-Type: application/json

{
  "prompt": "A beautiful sunset over mountains",
  "aspect_ratio": "16:9"
}
```

### 获取图片列表
```http
GET /images
```

### 登录验证
```http
POST /login
Content-Type: application/x-www-form-urlencoded

password=your_password
```

## 🔧 高级配置

### 自定义API端点

如果你使用代理服务或其他兼容的API端点：

```python
# 修改 app.py 中的 BASE_URL
BASE_URL = "http://your-proxy-server.com:port/api"
```

### 修改密码

```python
# 修改 app.py 中的密码
ADMIN_PASSWORD = "your_new_password"
```

### 自定义端口

```python
# 修改 app.py 中的端口
app.run(host='0.0.0.0', port=YOUR_PORT, debug=False)
```

## 🛡️ 安全说明

1. **密码保护** - 所有页面都需要密码验证
2. **Session管理** - 安全的会话管理
3. **API密钥** - API密钥不会暴露给前端
4. **文件安全** - 生成的图片存储在服务器本地

## 📱 移动端支持

本服务完全支持移动设备访问：
- 响应式设计适配各种屏幕尺寸
- 触屏友好的操作界面
- 优化的移动端图片显示

## 🔄 管理脚本

部署后会自动创建以下管理脚本：

```bash
# 启动服务
./start.sh

# 停止服务
./stop.sh

# 查看状态
./status.sh

# 查看日志
./logs.sh

# 重启服务
./restart.sh

# 完全卸载
./uninstall.sh
```

## 🐛 故障排除

### 常见问题

1. **API调用失败**
   - 检查API密钥是否正确
   - 确认BASE_URL是否可访问
   - 查看日志了解详细错误

2. **密码验证失败**
   - 确认密码配置正确
   - 清除浏览器缓存和Cookie

3. **端口被占用**
   - 修改配置中的端口号
   - 或停止占用端口的其他服务

4. **图片无法显示**
   - 检查static/images目录权限
   - 确认服务器防火墙设置

### 查看日志

```bash
# 查看应用日志
tail -f logs/app.log

# 查看错误日志
tail -f logs/error.log
```

## 📄 许可证

MIT License - 详见 [LICENSE](LICENSE) 文件

## 🤝 贡献

欢迎提交 Issue 和 Pull Request！

## ⭐ 支持项目

如果这个项目对你有帮助，请给个Star支持一下！