# 获取脚本所在目录作为源目录
$SRC = Split-Path -Parent $MyInvocation.MyCommand.Path

# 手动设置目标目录
$DST = Join-Path $Env:WSL_HOME "Builds\pico-examples"   # <-- 按需修改

Write-Host "源目录: $SRC"
Write-Host "目标目录: $DST"
Write-Host "开始同步..."

# Robocopy 同步
robocopy $SRC $DST /E /XO /R:0 /W:0

Write-Host "同步完成。"