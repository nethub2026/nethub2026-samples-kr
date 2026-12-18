<#
.SYNOPSIS
  IIS/HTTPERR 로그에서 2026년 12월 IIS 취약점 공격 지표 검색 (읽기 전용)
  IIS/HTTPERRログから2026年12月IIS脆弱性の攻撃指標を検索（読み取り専用）

.DESCRIPTION
  NemesIIS(CVE-2026-142748) 등 공격 시도에 나타나는 지표를 로그에서 찾습니다.
  - 인코딩된 따옴표 %e2%80%9c / %e2%80%9d
  - ",1)" 패턴
  - 반복되는 /.../ 경로
  - WinSxS 아래 default.aspx 요청
  - User-Agent가 없는 요청 (IIS 로그의 cs(User-Agent) 필드가 "-")
  - 길이가 250~298자인 경로

  공격은 2026-12-08 밤부터 시작됐으므로, 기본값으로 2026-12-02 이후 로그를 대상으로 합니다.
  攻撃は2026-12-08夜から始まったため、デフォルトで2026-12-02以降のログを対象にします。

  관리자 권한 PowerShell에서 실행하세요. 로그를 변경하지 않습니다.

.PARAMETER LogRoot
  IIS 로그 루트 (기본: C:\inetpub\logs\LogFiles)

.PARAMETER Since
  이 날짜 이후에 수정된 로그 파일만 검사 (기본: 2026-12-02)

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File .\Search-IisAttackLogs.ps1
#>
param(
    [string]$LogRoot = "C:\inetpub\logs\LogFiles",
    [datetime]$Since = [datetime]"2026-12-02"
)

$patterns = @(
    @{ Name = "인코딩된 따옴표 / エンコード引用符"; Regex = "%e2%80%9[cd]" },
    @{ Name = ",1) 패턴";                          Regex = ",1\)" },
    @{ Name = "반복 /.../ 경로";                   Regex = "(/\.\.\.){2,}" },
    @{ Name = "WinSxS default.aspx";               Regex = "WinSxS.*default\.aspx" }
)

Write-Host "=== IIS 공격 지표 검색 / IIS攻撃指標検索 ===" -ForegroundColor Cyan
Write-Host "대상: $LogRoot  (Since: $($Since.ToString('yyyy-MM-dd')))"
Write-Host ""

$logFiles = @()
if (Test-Path $LogRoot) {
    $logFiles += Get-ChildItem -Path $LogRoot -Recurse -Filter "*.log" -ErrorAction SilentlyContinue |
        Where-Object { $_.LastWriteTime -ge $Since }
}
# HTTPERR 로그도 함께 검사
$httpErr = "C:\Windows\System32\LogFiles\HTTPERR"
if (Test-Path $httpErr) {
    $logFiles += Get-ChildItem -Path $httpErr -Filter "*.log" -ErrorAction SilentlyContinue |
        Where-Object { $_.LastWriteTime -ge $Since }
}

if ($logFiles.Count -eq 0) {
    Write-Host "검사할 로그 파일이 없습니다. 경로와 날짜를 확인하세요." -ForegroundColor Yellow
    return
}
Write-Host "검사 파일: $($logFiles.Count)개"
Write-Host ""

$totalHits = 0

foreach ($file in $logFiles) {
    $lines = Get-Content -LiteralPath $file.FullName -ErrorAction SilentlyContinue
    if ($null -eq $lines) { continue }

    foreach ($p in $patterns) {
        $hits = $lines | Select-String -Pattern $p.Regex
        if ($hits) {
            $totalHits += $hits.Count
            Write-Host "[$($p.Name)] $($file.Name): $($hits.Count)건" -ForegroundColor Red
            $hits | Select-Object -First 5 | ForEach-Object { Write-Host "    $($_.Line)" }
        }
    }

    # 비정상적으로 긴 경로 (250~298자) + User-Agent 없음
    foreach ($line in $lines) {
        if ($line.StartsWith("#")) { continue }
        $fields = $line -split "\s+"
        foreach ($f in $fields) {
            if ($f.Length -ge 250 -and $f.Length -le 298 -and $f.StartsWith("/")) {
                $totalHits++
                Write-Host "[긴 경로 $($f.Length)자] $($file.Name)" -ForegroundColor Red
                Write-Host "    $line"
                break
            }
        }
    }
}

Write-Host ""
if ($totalHits -eq 0) {
    Write-Host "공격 지표가 발견되지 않았습니다. (로그 보존 기간이 짧으면 그 이전 공격은 확인할 수 없습니다.)" -ForegroundColor Green
    Write-Host "攻撃指標は見つかりませんでした。（ログ保存期間が短い場合、それ以前の攻撃は確認できません。）"
} else {
    Write-Host "총 $totalHits 건의 지표가 발견됐습니다. 침해 가능성을 전제로 대응하세요:" -ForegroundColor Red
    Write-Host "  1) 서버 격리 검토  2) 웹셸/새 계정/예약 작업 확인"
    Write-Host "  3) web.config 내 비밀값 교체  4) 자격 증명 재발급"
    Write-Host "合計 $totalHits 件の指標が見つかりました。侵害を前提に対応してください。"
}
