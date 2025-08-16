# 🎨 Imagen3 Web Service

A web service for image generation based on Google Imagen3 API, featuring password protection and one-click deployment to Linux servers. Utilizes 哈基米 API interface for high-quality image generation.

> English Version | [中文版本](README.md)

## 🌟 Features

- 🎨 **Beautiful Web Interface** - Modern responsive design
- 🔐 **Password Protection** - Secure access control
- 🚀 **One-Click Deployment** - Automated deployment script
- 📱 **Multi-Device Support** - Compatible with PC and mobile devices
- 🖼️ **Image Management** - History and image preview
- ⚙️ **Flexible Configuration** - Custom API endpoints and parameters

## 📸 Showcase

- Multiple aspect ratios: 1:1, 4:3, 3:4, 16:9, 9:16
- Real-time image generation and preview
- Image history management
- Secure password-protected access

## 🛠️ Tech Stack

- **Backend**: Python Flask
- **Frontend**: HTML5 + CSS3 + JavaScript
- **API**: Google Imagen3 API (via 哈基米)
- **Deployment**: Linux server support

## 📋 System Requirements

- Python 3.7+
- Linux server with SSH support
- Google 哈基米 API key

## 🚀 Quick Start

### Method 1: Local Deployment

1. **Clone the project**
```bash
git clone https://github.com/keggin-CHN/imagen3-web-service.git
cd imagen3-web-service
```

2. **Install dependencies**
```bash
pip install -r requirements.txt
```

3. **Configure environment**
```bash
# Edit configuration in app.py
GEMINI_API_KEY = "your_api_key_here"
BASE_URL = "your_api_base_url"
ADMIN_PASSWORD = "your_password"
```

4. **Start service**
```bash
python app.py
```

5. **Access service**
Open browser and visit `http://localhost:29797`

### Method 2: One-Click Remote Server Deployment

1. **Upload deployment script**
```bash
scp deploy.sh your_user@your_server:~/
```

2. **Run deployment script**
```bash
ssh your_user@your_server
chmod +x deploy.sh
./deploy.sh
```

3. **Follow prompts for configuration**
- 哈基米 API key
- API base URL
- Service port
- Access password

### Method 3: Windows Local One-Click Deployment

1. **Download project to Windows**
```powershell
# Download or clone project locally
git clone https://github.com/keggin-CHN/imagen3-web-service.git
cd imagen3-web-service
```

2. **Run PowerShell deployment script**
```powershell
# Run PowerShell as Administrator
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
.\deploy.ps1
```

3. **Follow prompts for configuration**
- 哈基米 API key
- API base URL
- Service port (default 5000)
- Access password

## 📝 Configuration

### API Configuration

```python
# 哈基米 API configuration
GEMINI_API_KEY = "your_gemini_api_key"
BASE_URL = "https://generativelanguage.googleapis.com"  # or proxy URL
```

### Password Configuration

```python
# Access password (recommend strong password)
ADMIN_PASSWORD = "your_secure_password"
```

### Port Configuration

```python
# Service port
PORT = 29797  # can be changed to other ports
```

## 🎯 Usage

1. **Access service** - Open service address in browser
2. **Enter password** - Login with configured password
3. **Generate image** - Input English description, select aspect ratio
4. **View results** - Real-time preview of generated images
5. **Manage images** - View generation history

## 📚 API Endpoints

### Generate Image
```http
POST /generate
Content-Type: application/json

{
  "prompt": "A beautiful sunset over mountains",
  "aspect_ratio": "16:9"
}
```

### Get Image List
```http
GET /images
```

### Login Authentication
```http
POST /login
Content-Type: application/x-www-form-urlencoded

password=your_password
```

## 🔧 Advanced Configuration

### Custom API Endpoint

If using proxy service or other compatible API endpoints:

```python
# Modify BASE_URL in app.py
BASE_URL = "http://your-proxy-server.com:port/api"
```

### Change Password

```python
# Modify password in app.py
ADMIN_PASSWORD = "your_new_password"
```

### Custom Port

```python
# Modify port in app.py
app.run(host='0.0.0.0', port=YOUR_PORT, debug=False)
```

## 🛡️ Security Notes

1. **Password Protection** - All pages require password verification
2. **Session Management** - Secure session management
3. **API Key Security** - API keys are not exposed to frontend
4. **File Security** - Generated images stored locally on server

## 📱 Mobile Support

This service fully supports mobile device access:
- Responsive design for various screen sizes
- Touch-friendly interface
- Optimized mobile image display

## 🔄 Management Scripts

The following management scripts are automatically created after deployment:

```bash
# Start service
./start.sh

# Stop service
./stop.sh

# Check status
./status.sh

# View logs
./logs.sh

# Restart service
./restart.sh

# Complete uninstall
./uninstall.sh
```

## 🐛 Troubleshooting

### Common Issues

1. **API Call Failure**
   - Check if API key is correct
   - Verify BASE_URL accessibility
   - Check logs for detailed errors

2. **Password Verification Failure**
   - Confirm password configuration is correct
   - Clear browser cache and cookies

3. **Port Occupied**
   - Modify port number in configuration
   - Or stop other services using the port

4. **Images Not Displaying**
   - Check static/images directory permissions
   - Verify server firewall settings

### View Logs

```bash
# View application logs
tail -f logs/app.log

# View error logs
tail -f logs/error.log
```

## 📄 License

MIT License - See [LICENSE](LICENSE) file for details

## 🤝 Contributing

Issues and Pull Requests are welcome!

## ⭐ Support

If this project helps you, please give it a Star!