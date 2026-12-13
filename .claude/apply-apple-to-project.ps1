# 현재 폴더(프로젝트)에 Apple 디자인 스킬 2개와 화면 규칙을 복사한다.
# 클라우드 세션으로 여는 저장소용: 클라우드 세션은 ~/.claude 를 읽지 못해서 저장소 안에 있어야 적용된다.
# 사용법: 프로젝트 폴더에서 PowerShell을 열고
#   powershell -ExecutionPolicy Bypass -File "$env:USERPROFILE\.claude\apply-apple-to-project.ps1"
# 먼저 동기화(클로드최신동기화.bat)를 한 번 돌려서 ~/.claude 에 스킬과 규칙이 있어야 한다.

$ErrorActionPreference = "Stop"
$globalClaude = Join-Path $env:USERPROFILE ".claude"
$target = (Get-Location).Path

if ($target.TrimEnd('\') -ieq $env:USERPROFILE.TrimEnd('\')) {
    Write-Host "실패: 홈 폴더에서는 실행하지 마세요. 프로젝트 폴더로 이동한 뒤 다시 실행하세요."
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

Write-Host "==> 적용 대상: $target"
foreach ($s in $skills) {
    $dest = Join-Path $target ".claude\skills\$s"
    New-Item -ItemType Directory -Force -Path $dest | Out-Null
    robocopy (Join-Path $globalClaude "skills\$s") $dest /MIR /NFL /NDL /NJH /NJS | Out-Null
    if ($LASTEXITCODE -ge 8) { Write-Host "실패: robocopy $s (코드 $LASTEXITCODE)"; exit 1 }
    Write-Host "  skill: $s"
}
$destRules = Join-Path $target ".claude\rules"
New-Item -ItemType Directory -Force -Path $destRules | Out-Null
Copy-Item $rule $destRules -Force
Write-Host "  rule : .claude\rules\apple-ui.md"

if (Get-Command git -ErrorAction SilentlyContinue) {
    git -C $target check-ignore -q ".claude/rules/apple-ui.md" 2>$null
    if ($LASTEXITCODE -eq 0) {
        Write-Host "경고: 이 저장소의 .gitignore 가 .claude 를 무시합니다. 커밋하려면 .gitignore 에 예외(!.claude/skills/, !.claude/rules/)를 추가하세요."
    }
}
Write-Host ""
Write-Host "완료. 클라우드 세션에서도 적용되려면 이 저장소에서 커밋하고 푸시하세요."
Write-Host "이 컴퓨터에서 여는 세션은 Claude Code 를 새로 시작하면 바로 적용됩니다."
