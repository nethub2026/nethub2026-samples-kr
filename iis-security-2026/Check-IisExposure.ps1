<#
.SYNOPSIS
  IIS 보안 이슈(2026년 12월) 해당 여부 점검 스크립트 (읽기 전용)
  IISセキュリティ問題（2026年12月）の該当有無を点検するスクリプト（読み取り専用）

.DESCRIPTION
  - IIS(W3SVC) 실행 여부
  - 애플리케이션 풀별 .NET CLR 버전 (v4.0 계열 = 레거시 ASP.NET, NemesIIS 대상)
  - 설치된 .NET Framework 버전
  - Windows 버전 (지원 종료 OS 여부 판단용)

  관리자 권한 PowerShell에서 실행하세요. 시스템을 변경하지 않습니다.
  管理者権限PowerShellで実行してください。システムは変更しません。

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File .\Check-IisExposure.ps1
#>

Write-Host "=== IIS 보안 이슈 해당 여부 점검 / IIS該当有無点検 ===" -ForegroundColor Cyan
Write-Host ""

# 1) Windows 버전
$os = Get-CimInstance Win32_OperatingSystem
Write-Host "[OS] $($os.Caption)  Build $($os.BuildNumber)"
if ($os.Caption -match "2012") {
    Write-Host "  !! Windows Server 2012 계열은 지원 종료로 NemesIIS 패치가 없습니다. 격리/이전을 검토하세요." -ForegroundColor Red
}
Write-Host ""

# 2) IIS 서비스 실행 여부
$iis = Get-Service -Name W3SVC -ErrorAction SilentlyContinue
if ($null -eq $iis) {
    Write-Host "[IIS] W3SVC 서비스가 없습니다. IIS가 설치되지 않은 것으로 보입니다." -ForegroundColor Green
    Write-Host "      W3SVCサービスがありません。IIS未インストールと思われます。"
    return
}
Write-Host "[IIS] W3SVC 상태: $($iis.Status)"
Write-Host ""

# 3) 애플리케이션 풀 CLR 버전
Write-Host "[앱 풀 / アプリプール] .NET CLR 버전"
$legacyPools = @()
try {
    Import-Module WebAdministration -ErrorAction Stop
    Get-ChildItem IIS:\AppPools | ForEach-Object {
        $clr = $_.managedRuntimeVersion
        if ([string]::IsNullOrEmpty($clr)) { $clr = "(No Managed Code)" }
        Write-Host "  - $($_.Name): $clr  (상태: $($_.State))"
        if ($clr -like "v4*" -or $clr -like "v2*") { $legacyPools += $_.Name }
    }
} catch {
    Write-Host "  WebAdministration 모듈을 불러올 수 없습니다. IIS 관리 도구가 설치돼 있는지 확인하세요." -ForegroundColor Yellow
}
Write-Host ""

if ($legacyPools.Count -gt 0) {
    Write-Host "  !! 레거시 ASP.NET(.NET Framework) 앱 풀 발견: $($legacyPools -join ', ')" -ForegroundColor Red
    Write-Host "     NemesIIS(CVE-2026-142748) 대상일 수 있습니다. 12월 .NET Framework 업데이트를 최우선 적용하세요."
    Write-Host "     NemesIIS対象の可能性があります。12月の.NET Framework更新を最優先で適用してください。"
} else {
    Write-Host "  레거시 ASP.NET 앱 풀이 없습니다. NemesIIS 직접 대상은 아닐 가능성이 높습니다." -ForegroundColor Green
    Write-Host "  (단, iis2bleed/경로 우회는 Windows 업데이트 대상이므로 패치는 여전히 필요합니다.)"
}
Write-Host ""

# 4) .NET Framework 버전 (레지스트리 Release 값)
Write-Host "[.NET Framework] 설치 버전"
$ndp = "HKLM:\SOFTWARE\Microsoft\NET Framework Setup\NDP\v4\Full"
if (Test-Path $ndp) {
    $release = (Get-ItemProperty $ndp).Release
    $version = (Get-ItemProperty $ndp).Version
    Write-Host "  Version: $version  (Release: $release)"
    Write-Host "  4.6.2~4.8.1 범위는 NemesIIS 영향 범위입니다. 12월 보안 업데이트 적용 여부를 확인하세요."
} else {
    Write-Host "  .NET Framework 4.x가 설치되지 않았습니다."
}
Write-Host ""

# 5) 최근 설치된 업데이트 (참고)
Write-Host "[최근 업데이트 / 最近の更新] 상위 10건"
Get-HotFix | Sort-Object InstalledOn -Descending | Select-Object -First 10 |
    Format-Table HotFixID, Description, InstalledOn -AutoSize

Write-Host "점검 완료. 패치 순서와 로그 점검은 README를 참고하세요."
Write-Host "点検完了。パッチ順序とログ点検はREADMEを参照してください。"
