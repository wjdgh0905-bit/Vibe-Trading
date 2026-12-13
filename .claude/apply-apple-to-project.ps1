# 현재 폴더(프로젝트)에 Apple 디자인 스킬 2개와 화면 규칙을 복사한다.
# 클라우드 세션으로 여는 저장소용: 클라우드 세션은 ~/.claude 를 읽지 못해서 저장소 안에 있어야 적용된다.
# 사용법: 프로젝트 폴더에서 아래 명령을 실행한다 (.ps1 을 그냥 실행하면 기본 실행 정책에 막힌다).
#   PowerShell : powershell -NoProfile -ExecutionPolicy Bypass -File "$env:USERPROFILE\.claude\apply-apple-to-project.ps1"
#   cmd        : powershell -NoProfile -ExecutionPolicy Bypass -File "%USERPROFILE%\.claude\apply-apple-to-project.ps1"
# 먼저 동기화(클로드최신동기화.bat)를 한 번 돌려서 ~/.claude 에 스킬과 규칙이 있어야 한다.
# 주의: 이 파일은 UTF-8 BOM 으로 저장돼 있어야 한다. Windows PowerShell 5.1 은 BOM 이 없으면 한글이 깨진다.

$ErrorActionPreference = "Stop"
$globalClaude = Join-Path $env:USERPROFILE ".claude"
$target = (Get-Location).Path

function Test-Under([string]$path, [string]$root) {
    $p = $path.TrimEnd('\') + '\'
    $r = $root.TrimEnd('\') + '\'
    return $p.StartsWith($r, [StringComparison]::OrdinalIgnoreCase)
}

# git 은 오류를 stderr 로 내보내서, 5.1 에서 Stop 상태로 부르면 예외가 난다. 호출하는 동안만 Continue 로 바꾼다.
function Invoke-Git([string[]]$GitArgs) {
    $prev = $ErrorActionPreference
    $ErrorActionPreference = "Continue"
    try {
        $out = & git -C $target @GitArgs 2>&1
        $code = $LASTEXITCODE
        return @{ Code = $code; Out = @($out | ForEach-Object { "$_" }) }
    } finally {
        $ErrorActionPreference = $prev
    }
}

if ($target.TrimEnd('\') -ieq $env:USERPROFILE.TrimEnd('\')) {
    Write-Host "실패: 홈 폴더에서는 실행하지 마세요. 프로젝트 폴더로 이동한 뒤 다시 실행하세요."
    exit 1
}
if (Test-Under $target $globalClaude) {
    Write-Host "실패: ~/.claude 안에서는 실행하지 마세요. 프로젝트 폴더로 이동한 뒤 다시 실행하세요."
    exit 1
}

$skills = @("apple-hig", "apple-motion")
$rule = Join-Path $globalClaude "rules\apple-ui.md"
foreach ($s in $skills) {
    if (-not (Test-Path (Join-Path $globalClaude "skills\$s\SKILL.md"))) {
        Write-Host "실패: $s 스킬이 ~/.claude/skills 에 없습니다. 클로드최신동기화.bat 을 먼저 실행하세요."
        exit 1
    }
}
if (-not (Test-Path $rule)) {
    Write-Host "실패: ~/.claude/rules/apple-ui.md 가 없습니다. 클로드최신동기화.bat 을 먼저 실행하세요."
    exit 1
}

# 이미 있는 파일을 덮어쓰기 전에 안전 확인 (복사는 robocopy /MIR 이라 폴더를 통째로 맞춘다)
$destPaths = @(".claude/skills/apple-hig", ".claude/skills/apple-motion", ".claude/rules/apple-ui.md")
$existing = $destPaths | Where-Object { Test-Path (Join-Path $target $_) }
$inGit = $false
if (Get-Command git -ErrorAction SilentlyContinue) {
    $inGit = ((Invoke-Git @("rev-parse", "--is-inside-work-tree")).Code -eq 0)
}
if ($existing) {
    if (-not $inGit) {
        Write-Host "실패: 이미 있는 파일을 덮어쓰게 되는데 git 저장소가 아니라 되돌릴 수 없습니다. 아래를 직접 지우거나 옮긴 뒤 다시 실행하세요:"
        $existing | ForEach-Object { Write-Host "  $_" }
        exit 1
    }
    $st = Invoke-Git (@("status", "--porcelain", "--") + $destPaths)
    $dirty = @($st.Out | Where-Object { $_ -and -not $_.StartsWith("??") })
    if ($dirty.Count -gt 0) {
        Write-Host "실패: 아래 파일에 커밋하지 않은 변경이 있어서 덮어쓰면 사라집니다. 커밋하거나 stash 한 뒤 다시 실행하세요:"
        $dirty | ForEach-Object { Write-Host "  $_" }
        exit 1
    }
}

Write-Host "==> 적용 대상: $target"
foreach ($s in $skills) {
    $dest = Join-Path $target ".claude\skills\$s"
    New-Item -ItemType Directory -Force -Path $dest | Out-Null
    # 유지보수용 파일(테스트, 업스트림 갱신 도구)은 프로젝트에 넣지 않는다: 프로젝트의 테스트 러너가 집어갈 수 있다.
    robocopy (Join-Path $globalClaude "skills\$s") $dest /MIR /XF *.test.mjs sync-plugin.mjs pull-hig.mjs /NFL /NDL /NJH /NJS | Out-Null
    if ($LASTEXITCODE -ge 8) { Write-Host "실패: robocopy $s (코드 $LASTEXITCODE)"; exit 1 }
    Write-Host "  skill: $s"
}
$destRules = Join-Path $target ".claude\rules"
New-Item -ItemType Directory -Force -Path $destRules | Out-Null
Copy-Item $rule $destRules -Force
Write-Host "  rule : .claude\rules\apple-ui.md"

if ($inGit) {
    $ignored = @($destPaths | ForEach-Object {
        if ($_ -like "*.md") { $_ } else { "$_/SKILL.md" }
    } | Where-Object { (Invoke-Git @("check-ignore", "-q", $_)).Code -eq 0 })
    if ($ignored.Count -gt 0) {
        Write-Host ""
        Write-Host "경고: 이 저장소의 .gitignore 가 아래 파일을 무시합니다. 이대로는 커밋되지 않아 클라우드 세션에 적용되지 않습니다:"
        $ignored | ForEach-Object { Write-Host "  $_" }
        Write-Host "해결: .gitignore 에 '.claude/' 가 있으면 '.claude/*' 로 바꾸고, 그 아래에 '!.claude/skills/' 와 '!.claude/rules/' 두 줄을 추가하세요."
        Write-Host "      (폴더 통째로 무시하면 '!' 예외 줄이 먹히지 않습니다.) 또는 필요한 것만 골라 강제로 추가: git add -f .claude/skills/apple-hig .claude/skills/apple-motion .claude/rules/apple-ui.md"
    }
}
Write-Host ""
Write-Host "완료. 클라우드 세션에서도 적용되려면 이 저장소에서 커밋하고 푸시하세요."
Write-Host "이미 열려 있는 세션(클라우드 포함)은 규칙을 시작할 때만 읽으므로 새로 시작해야 적용됩니다."
Write-Host "규칙을 나중에 고치면 이 프로젝트에서도 이 명령을 다시 실행하고 커밋해야 최신이 됩니다."
