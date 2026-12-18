# Threadsダッシュボードのデータを、非公開リポジトリ(threads-auto-post)から取り込んで公開リポジトリへ送る。
# 活動ダッシュボードの run-update.ps1 から3時間ごとに呼ばれる。単体実行も可。
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
Set-Location $root
$gh = 'C:\Program Files\GitHub CLI\gh.exe'
$git = 'C:\Program Files\Git\cmd\git.exe'
$env:GIT_CONFIG_COUNT = '1'; $env:GIT_CONFIG_KEY_0 = 'safe.directory'; $env:GIT_CONFIG_VALUE_0 = ($root -replace '\\', '/')
if (-not $env:GH_TOKEN) { $env:GH_TOKEN = (& $gh auth token) }

& $git pull --rebase -q
foreach ($f in 'insights.csv', 'account_insights.json') {
    $b64 = & $gh api "repos/oyusuke0603/threads-auto-post/contents/$f" --jq .content
    $bytes = [Convert]::FromBase64String(($b64 -replace '[^A-Za-z0-9+/=]', ''))
    [System.IO.File]::WriteAllBytes((Join-Path $root "data\$f"), $bytes)
}
& $git add data
& $git diff --cached --quiet
if ($LASTEXITCODE -ne 0) {
    & $git -c user.name=oyusuke0603 -c user.email=o.yusuke0603@gmail.com commit -q -m 'auto: update threads data'
    & $git pull --rebase -q
    & $git push -q
}
