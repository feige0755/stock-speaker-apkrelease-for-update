@echo off
chcp 65001 >nul
setlocal EnableDelayedExpansion
cd /d "%~dp0"
set "list="
rem 用 dir 枚举分卷：避免 echo|findstr 的尾随空格导致 $ 锚点匹配失败
rem 注意 Windows 通配符 ? 可匹配零字符，TingNiu.apk.??? 会连整包 TingNiu.apk 一起匹配，必须排除
for /f "delims=" %%F in ('dir /b /a-d "TingNiu.apk.???" 2^>nul') do (
    if /i not "%%F"=="TingNiu.apk" (
        if defined list (set "list=!list!+%%F") else (set "list=%%F")
    )
)
if not defined list (
    echo 没有找到 TingNiu.apk.001 这样的分卷
    pause
    exit /b 1
)
del /f /q TingNiu-new.apk >nul 2>nul
copy /b !list! TingNiu-new.apk >nul
if errorlevel 1 (
    echo 合并失败
    pause
    exit /b 1
)
move /y TingNiu-new.apk TingNiu.apk >nul
echo 已还原 TingNiu.apk
if exist TingNiu.apk.sha256 goto check_sha256
if exist TingNiu.apk.sha1 goto check_sha1
goto done

:check_sha256
powershell -NoProfile -Command "$expect=(Get-Content -Raw 'TingNiu.apk.sha256').Trim().ToLower(); $actual=(Get-FileHash -Algorithm SHA256 'TingNiu.apk').Hash.ToLower(); if ($expect -eq $actual) { 'SHA256 一致' } else { 'SHA256 不一致'; exit 1 }"
if errorlevel 1 (
    echo 校验失败，请重新下载全部分卷
    pause
    exit /b 1
)
goto done

:check_sha1
powershell -NoProfile -Command "$expect=(Get-Content -Raw 'TingNiu.apk.sha1').Trim().ToLower(); $actual=(Get-FileHash -Algorithm SHA1 'TingNiu.apk').Hash.ToLower(); if ($expect -eq $actual) { 'SHA1 一致' } else { 'SHA1 不一致'; exit 1 }"
if errorlevel 1 (
    echo 校验失败，请重新下载全部分卷
    pause
    exit /b 1
)

:done
pause
exit /b 0
