# Imagen3 Web Service PowerShell部署脚本
# 适用于Windows系统

param(
    [string]$ApiKey = "",
    [string]$BaseUrl = "https://generativelanguage.googleapis.com",
    [int]$Port = 5000,
    [string]$Password = ""
)

# 颜色输出函数
function Write-ColorOutput {
    param(
        [string]$Message,
        [string]$Color = "White"
    )
    Write-Host $Message -ForegroundColor $Color
}

function Write-Info {
    param([string]$Message)
    Write-ColorOutput "[INFO] $Message" "Green"
}

function Write-Warn {
    param([string]$Message)
    Write-ColorOutput "[WARN] $Message" "Yellow"
}

function Write-Error {
    param([string]$Message)
    Write-ColorOutput "[ERROR] $Message" "Red"
}

function Write-Step {
    param([string]$Message)
    Write-Host ""
    Write-ColorOutput "=== $Message ===" "Cyan"
}

# 显示欢迎信息
function Show-Welcome {
    Write-Host ""
    Write-ColorOutput "================================================================" "Cyan"
    Write-ColorOutput "🎨 Imagen3 Web Service Windows部署脚本" "Cyan"
    Write-ColorOutput "================================================================" "Cyan"
    Write-ColorOutput "本脚本将在Windows系统上部署基于哈基米(Gemini)的图像生成服务" "Cyan"
    Write-ColorOutput "================================================================" "Cyan"
    Write-Host ""
}

# 检查系统环境
function Test-SystemRequirements {
    Write-Step "检查Windows系统环境"
    
    # 检查PowerShell版本
    $psVersion = $PSVersionTable.PSVersion
    Write-Info "PowerShell版本: $psVersion"
    
    # 检查Windows版本
    $osInfo = Get-CimInstance Win32_OperatingSystem
    Write-Info "操作系统: $($osInfo.Caption) $($osInfo.Version)"
    
    # 检查Python
    try {
        $pythonVersion = python --version 2>&1
        Write-Info "Python版本: $pythonVersion"
    }
    catch {
        Write-Error "Python未安装或未添加到PATH，请先安装Python 3.7+"
        Write-Host "下载地址: https://www.python.org/downloads/"
        exit 1
    }
    
    # 检查pip
    try {
        $pipVersion = pip --version 2>&1
        Write-Info "pip版本: $pipVersion"
    }
    catch {
        Write-Error "pip未安装"
        exit 1
    }
}

# 获取用户配置
function Get-UserConfiguration {
    Write-Step "获取配置信息"
    
    if (-not $ApiKey) {
        Write-Host "请输入你的哈基米(Gemini) API密钥:"
        Write-Host "获取地址: https://aistudio.google.com/app/apikey"
        $script:ApiKey = Read-Host "API密钥"
    }
    
    if (-not $BaseUrl) {
        Write-Host "请输入API基础URL (默认: https://generativelanguage.googleapis.com):"
        $input = Read-Host "Base URL"
        if ($input) { $script:BaseUrl = $input }
    }
    
    if (-not $Port) {
        Write-Host "请输入服务端口 (默认: 5000):"
        $input = Read-Host "端口"
        if ($input) { $script:Port = [int]$input }
    }
    
    if (-not $Password) {
        Write-Host "请设置访问密码:"
        $script:Password = Read-Host "密码" -AsSecureString
        $script:Password = [Runtime.InteropServices.Marshal]::PtrToStringAuto([Runtime.InteropServices.Marshal]::SecureStringToBSTR($script:Password))
    }
    
    Write-Info "配置信息:"
    Write-Info "  API密钥: $($ApiKey.Substring(0, [Math]::Min(10, $ApiKey.Length)))..."
    Write-Info "  Base URL: $BaseUrl"
    Write-Info "  端口: $Port"
    Write-Info "  密码: ******"
}

# 安装依赖
function Install-Dependencies {
    Write-Step "安装Python依赖包"
    
    if (-not (Test-Path "requirements.txt")) {
        Write-Error "requirements.txt 文件不存在"
        exit 1
    }
    
    try {
        Write-Info "正在安装依赖包..."
        pip install -r requirements.txt --user
        Write-Info "依赖包安装完成"
    }
    catch {
        Write-Error "依赖包安装失败: $_"
        exit 1
    }
}

# 创建配置文件
function New-ConfigurationFile {
    Write-Step "创建配置文件"
    
    # 修改app.py中的配置
    if (Test-Path "app.py") {
        $content = Get-Content "app.py" -Raw
        
        # 替换配置项
        $content = $content -replace 'GEMINI_API_KEY = ".*"', "GEMINI_API_KEY = `"$ApiKey`""
        $content = $content -replace 'BASE_URL = ".*"', "BASE_URL = `"$BaseUrl`""
        $content = $content -replace 'ADMIN_PASSWORD = ".*"', "ADMIN_PASSWORD = `"$Password`""
        $content = $content -replace 'port=\d+', "port=$Port"
        
        Set-Content "app.py" $content
        Write-Info "配置文件更新完成"
    } else {
        Write-Error "app.py 文件不存在"
        exit 1
    }
}

# 创建目录结构
function New-ProjectStructure {
    Write-Step "创建项目目录结构"
    
    $directories = @("static", "static\images", "logs")
    
    foreach ($dir in $directories) {
        if (-not (Test-Path $dir)) {
            New-Item -ItemType Directory -Path $dir -Force
            Write-Info "创建目录: $dir"
        }
    }
    
    # 创建 .gitkeep 文件
    New-Item -ItemType File -Path "static\images\.gitkeep" -Force
    New-Item -ItemType File -Path "logs\.gitkeep" -Force
}

# 测试API连接
function Test-ApiConnection {
    Write-Step "测试API连接"
    
    try {
        $testUrl = "$BaseUrl/v1beta/models"
        $response = Invoke-WebRequest -Uri $testUrl -Method Get -Headers @{"x-goog-api-key" = $ApiKey} -UseBasicParsing
        Write-Info "API连接测试成功"
    }
    catch {
        Write-Warn "API连接测试失败，但服务仍可启动: $_"
    }
}

# 创建管理脚本
function New-ManagementScripts {
    Write-Step "创建Windows管理脚本"
    
    # 启动脚本
    $startScript = @"
@echo off
echo Starting Imagen3 Web Service...
python app.py
"@
    Set-Content "start.bat" $startScript
    
    # 停止脚本
    $stopScript = @"
@echo off
echo Stopping Imagen3 Web Service...
taskkill /f /im python.exe /fi "windowtitle eq Imagen3 Web Service"
"@
    Set-Content "stop.bat" $stopScript
    
    # 状态检查脚本
    $statusScript = @"
@echo off
echo Checking Imagen3 Web Service status...
netstat -an | findstr :$Port
if %errorlevel% == 0 (
    echo Service is running on port $Port
) else (
    echo Service is not running
)
"@
    Set-Content "status.bat" $statusScript
    
    Write-Info "管理脚本创建完成:"
    Write-Info "  start.bat - 启动服务"
    Write-Info "  stop.bat - 停止服务"
    Write-Info "  status.bat - 检查状态"
}

# 启动服务
function Start-Service {
    Write-Step "启动服务"
    
    Write-Info "正在启动Imagen3 Web Service..."
    Write-Info "服务将在端口 $Port 上运行"
    Write-Info ""
    Write-Info "🔗 访问地址:"
    Write-Info "  http://localhost:$Port"
    Write-Info "  http://127.0.0.1:$Port"
    Write-Info ""
    Write-Info "📝 管理命令:"
    Write-Info "  启动服务: start.bat"
    Write-Info "  停止服务: stop.bat"
    Write-Info "  查看状态: status.bat"
    Write-Info ""
    Write-Info "按 Ctrl+C 停止服务"
    Write-Info ""
    
    # 启动Python应用
    python app.py
}

# 主函数
function Main {
    Show-Welcome
    Test-SystemRequirements
    Get-UserConfiguration
    New-ProjectStructure
    Install-Dependencies
    New-ConfigurationFile
    Test-ApiConnection
    New-ManagementScripts
    
    Write-Host ""
    Write-ColorOutput "🎉 部署完成!" "Green"
    Write-Host ""
    
    $choice = Read-Host "是否立即启动服务? (y/n)"
    if ($choice -eq "y" -or $choice -eq "Y") {
        Start-Service
    } else {
        Write-Info "稍后可以运行 start.bat 启动服务"
    }
}

# 运行主函数
Main
