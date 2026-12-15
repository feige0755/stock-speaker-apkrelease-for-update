@echo off
chcp 65001 >nul
setlocal EnableDelayedExpansion
cd /d "%~dp0"
set "list="
rem 用 dir 枚举分卷；排除整包 TingNiuHarmony.hap 本身
for /f "delims=" %%F in ('dir /b /a-d "TingNiuHarmony.hap.???" 2^>nul') do (
    if /i not "%%F"=="TingNiuHarmony.hap" (
        if defined list (set "list=!list!+%%F") else (set "list=%%F")
    )
)
if not defined list (
    echo 没有找到 TingNiuHarmony.hap.001 这样的分卷
    pause
    exit /b 1
)
del /f /q TingNiuHarmony-new.hap >nul 2>nul
copy /b !list! TingNiuHarmony-new.hap >nul
if errorlevel 1 (
    echo 合并失败
    pause
    exit /b 1
)
move /y TingNiuHarmony-new.hap TingNiuHarmony.hap >nul
echo 已还原 TingNiuHarmony.hap
if exist TingNiuHarmony.hap.sha256 goto check_sha256
if exist TingNiuHarmony.hap.sha1 goto check_sha1
goto done

:check_sha256
powershell -NoProfile -Command "$expect=(Get-Content -Raw 'TingNiuHarmony.hap.sha256').Trim().ToLower(); $actual=(Get-FileHash -Algorithm SHA256 'TingNiuHarmony.hap').Hash.ToLower(); if ($expect -eq $actual) { 'SHA256 一致' } else { 'SHA256 不一致'; exit 1 }"
if errorlevel 1 (
    echo 校验失败，请重新下载全部分卷
    pause
    exit /b 1
)
goto done

:check_sha1
powershell -NoProfile -Command "$expect=(Get-Content -Raw 'TingNiuHarmony.hap.sha1').Trim().ToLower(); $actual=(Get-FileHash -Algorithm SHA1 'TingNiuHarmony.hap').Hash.ToLower(); if ($expect -eq $actual) { 'SHA1 一致' } else { 'SHA1 不一致'; exit 1 }"
if errorlevel 1 (
    echo 校验失败，请重新下载全部分卷
    pause
    exit /b 1
)

:done
pause
exit /b 0
