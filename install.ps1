# 논문 선행연구용 스킬 (for Windows) 설치 스크립트
# 실행: 이 폴더에서 PowerShell을 열고
#   powershell -ExecutionPolicy Bypass -File .\install.ps1
# 하는 일: Python 확인 -> KCI 키 입력 -> 연결 점검 -> Claude Desktop 설정 파일에 korean-research 추가(백업 후)

$ErrorActionPreference = 'Stop'
try { [Console]::OutputEncoding = [System.Text.Encoding]::UTF8 } catch {}

$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$server = Join-Path $here 'research_mcp.py'

function Say($msg, $color = 'Gray') { Write-Host $msg -ForegroundColor $color }

Say ''
Say '=== 논문 선행연구용 스킬 (for Windows) 설치 ===' 'Cyan'

if (-not (Test-Path $server)) {
    Say "[실패] research_mcp.py 를 찾지 못했습니다: $server" 'Red'
    Say '압축을 푼 폴더 안에서 이 스크립트를 실행해 주세요.' 'Red'
    exit 1
}

# ---------------------------------------------------------------- 1. Python 찾기
function Test-PythonExe($exe) {
    try {
        $out = & $exe -c "import sys; print(sys.executable); sys.exit(0 if sys.version_info >= (3, 9) else 3)" 2>$null
        if ($LASTEXITCODE -eq 0 -and $out) { return ($out | Select-Object -First 1).Trim() }
        if ($LASTEXITCODE -eq 3) { return 'TOO_OLD' }
    } catch {}
    return $null
}

function Find-Python {
    $py = Get-Command py -ErrorAction SilentlyContinue
    if ($py) {
        try {
            $out = & py -3 -c "import sys; print(sys.executable); sys.exit(0 if sys.version_info >= (3, 9) else 3)" 2>$null
            if ($LASTEXITCODE -eq 0 -and $out) { return ($out | Select-Object -First 1).Trim() }
            if ($LASTEXITCODE -eq 3) { return 'TOO_OLD' }
        } catch {}
    }
    foreach ($name in @('python', 'python3')) {
        $cmd = Get-Command $name -ErrorAction SilentlyContinue
        if ($cmd -and ($cmd.Source -notlike '*\WindowsApps\*')) {
            $r = Test-PythonExe $cmd.Source
            if ($r) { return $r }
        }
    }
    $roots = @("$env:LOCALAPPDATA\Programs\Python", "$env:ProgramFiles\Python*", "${env:ProgramFiles(x86)}\Python*")
    foreach ($root in $roots) {
        $found = Get-ChildItem -Path $root -Filter python.exe -Recurse -ErrorAction SilentlyContinue | Sort-Object FullName -Descending
        foreach ($f in $found) {
            $r = Test-PythonExe $f.FullName
            if ($r -and $r -ne 'TOO_OLD') { return $r }
        }
    }
    return $null
}

Say ''
Say '[1/4] Python 확인 중...'
$pyExe = Find-Python
if (-not $pyExe -or $pyExe -eq 'TOO_OLD') {
    Say ''
    Say '!!! Python 3.9 이상이 필요합니다. 이 도구는 Python 없이는 작동하지 않습니다. !!!' 'Red'
    if ($pyExe -eq 'TOO_OLD') { Say '설치된 Python이 너무 오래됐습니다 (3.9 미만).' 'Red' }
    Say '1) python.org 에서 Windows installer (64-bit)를 받아 설치하세요.' 'Yellow'
    Say '2) 설치 첫 화면에서 "Add python.exe to PATH"를 꼭 체크하세요.' 'Yellow'
    Say '3) 설치 후 이 창을 닫고 새 PowerShell에서 install.ps1을 다시 실행하세요.' 'Yellow'
    try { Start-Process 'https://www.python.org/downloads/windows/' } catch {}
    exit 1
}
Say "[성공] Python: $pyExe" 'Green'

# ---------------------------------------------------------------- 2. KCI 키
Say ''
Say '[2/4] KCI Open API 키를 입력하세요 (kci.go.kr에서 발급, 승인 메일에 있는 숫자).'
$key = ''
while (-not $key) { $key = (Read-Host 'KCI API 키').Trim() }

# ---------------------------------------------------------------- 3. 연결 점검
Say ''
Say '[3/4] 연결 점검 중...'
$env:KCI_API_KEY = $key
$env:PYTHONUTF8 = '1'
$env:PYTHONIOENCODING = 'utf-8'
& $pyExe $server --check
if ($LASTEXITCODE -ne 0) {
    Say ''
    Say '[주의] 점검에서 실패한 항목이 있습니다. 위 메시지를 확인하세요.' 'Yellow'
    Say 'KCI만 실패했다면 키 오타이거나, KCI 신청 IP와 지금 인터넷 IP가 다를 수 있습니다.' 'Yellow'
    $ans = Read-Host '그래도 Claude 설정에 추가할까요? (y/N)'
    if ($ans -notmatch '^[yY]') { Say '설치를 멈췄습니다.'; exit 1 }
}

# ---------------------------------------------------------------- 4. Claude Desktop 설정
Say ''
Say '[4/4] Claude Desktop 설정 파일에 추가 중...'

$targets = New-Object System.Collections.Generic.List[string]
$targets.Add((Join-Path $env:APPDATA 'Claude\claude_desktop_config.json'))
$storeDirs = Get-ChildItem -Path (Join-Path $env:LOCALAPPDATA 'Packages') -Directory -Filter '*Claude*' -ErrorAction SilentlyContinue
foreach ($d in $storeDirs) {
    $p = Join-Path $d.FullName 'LocalCache\Roaming\Claude'
    if (Test-Path $p) { $targets.Add((Join-Path $p 'claude_desktop_config.json')) }
}

function Write-ClaudeConfig($cfgPath) {
    $dir = Split-Path -Parent $cfgPath
    if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
    $cfg = $null
    if (Test-Path $cfgPath) {
        Copy-Item $cfgPath "$cfgPath.bak" -Force
        $raw = [System.IO.File]::ReadAllText($cfgPath)
        if ($raw.Trim()) {
            try { $cfg = $raw | ConvertFrom-Json }
            catch { throw "기존 설정 파일이 올바른 JSON이 아닙니다: $cfgPath (백업: $cfgPath.bak)" }
        }
    }
    if (-not $cfg) { $cfg = New-Object PSObject }
    if (-not ($cfg.PSObject.Properties.Name -contains 'mcpServers')) {
        $cfg | Add-Member -NotePropertyName 'mcpServers' -NotePropertyValue (New-Object PSObject)
    }
    $entry = [ordered]@{
        command = $pyExe
        args    = @($server)
        env     = [ordered]@{
            KCI_API_KEY      = $key
            PYTHONUTF8       = '1'
            PYTHONIOENCODING = 'utf-8'
        }
    }
    if ($cfg.mcpServers.PSObject.Properties.Name -contains 'korean-research') {
        $cfg.mcpServers.'korean-research' = $entry
    } else {
        $cfg.mcpServers | Add-Member -NotePropertyName 'korean-research' -NotePropertyValue $entry
    }
    $json = $cfg | ConvertTo-Json -Depth 20
    $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
    [System.IO.File]::WriteAllText($cfgPath, $json, $utf8NoBom)
    Say "[성공] $cfgPath" 'Green'
}

foreach ($t in $targets) { Write-ClaudeConfig $t }

Say ''
Say '=== 설치 완료 ===' 'Cyan'
Say '1) Claude Desktop을 완전히 종료하세요 (작업 표시줄 트레이 아이콘 -> Quit).'
Say '2) 다시 실행하면 도구 목록에 korean-research가 보입니다.'
Say '3) 스킬: Claude 설정 -> Capabilities -> Skills 에서 korean-lit-review.zip 을 올리세요.'
Say '4) 써 보기: "신어 형성 선행연구를 2010년 이후로 찾아서 표로 정리해줘"'
Say ''
