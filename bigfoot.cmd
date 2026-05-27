@if defined DEBUG goto body
@echo off
:body

set "TAR_titan=_classic_titan_"
set "TAR_era=_classic_era_"
set "TAR_classic=_classic_"
set "TAR_retail=_retail_"

set "SITE_titan=https://bigfoot.lanzouv.com/b00rn3umwj"
set "SITE_classic=https://bigfoot.lanzoum.com/b00rn1ki7i"
set "SITE_retail=https://bigfoot.lanzoum.com/b00rn1kjjg"
set "SITE_era=https://bigfoot.lanzoum.com/b00rn1kivc"

set "WOW=C:\Program Files (x86)\World of Warcraft"
set "FILEMORE=https://bigfoot.lanzouv.com/filemoreajax.php?"
set "ROOTSITE=https://bigfoot.lanzouv.com"
set "VER=titan"
set "WK=%TEMP%\.bigfoot"
set "FORCE="
set "REFRESH="

if not exist "%WK%" mkdir "%WK%"

:parse
if "%~1"=="" goto main
if "%~1"=="--home" set "WOW=%~2" & shift & shift & goto parse
if "%~1"=="--force" set "FORCE=1" & shift & goto parse
if "%~1"=="--refresh" set "REFRESH=1" & shift & goto parse
set "VER=%~1" & shift & goto parse

:main
call set "m$site=%%SITE_%VER%%%"
call set "m$tar=%%TAR_%VER%%%"


if not exist "%WOW%\%m$tar%" goto not_installed

echo [1;36m[Site][0;36m%m$site%[1;30m ...[0m
curl "%m$site%" > "%WK%\%VER%.html"

set "m$t=" & set "m$k="
for /f "eol=; skip=2 tokens=4 delims='; " %%i in ('type "%WK%\%VER%.html" ^| findstr var') do (
    call :capture "%%~i" m$t m$k || goto main_data
)

:main_data
call :data lx
call :data fid
call :data uid

:main_check_version
call :latest m$id m$name

echo [1;36m[*][0;36m%ROOTSITE%/filemoreajax.php?file=%data$fid%[1;30m ...[0m
curl ^"%ROOTSITE%/filemoreajax.php?file=%data$fid%^" ^
  -H ^"accept: application/json, text/javascript, */*^" ^
  -H ^"accept-language: zh-CN,zh;q=0.9,en;q=0.8,en-GB;q=0.7,en-US;q=0.6,fr;q=0.5,zh-TW;q=0.4^" ^
  -H ^"content-type: application/x-www-form-urlencoded^" ^
  -H ^"origin: %ROOTSITE%^" ^
  -H ^"referer: %m$site%^" ^
  -H ^"sec-ch-ua: ^\^"Chromium^\^";v=^\^"142^\^", ^\^"Microsoft Edge^\^";v=^\^"142^\^", ^\^"Not_A Brand^\^";v=^\^"99^\^"^" ^
  -H ^"sec-fetch-dest: empty^" ^
  -H ^"sec-fetch-mode: cors^" ^
  -H ^"sec-fetch-site: same-origin^" ^
  -H ^"user-agent: Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36 Edg/142.0.0.0^" ^
  -H ^"x-requested-with: XMLHttpRequest^" ^
  --data-raw ^"lx=%data$lx%^&fid=%data$fid%^&uid=%data$uid%^&pg=1^&rep=0^&t=%m$t%^&k=%m$k%^&up=1^&vip=0^&webfoldersign=^" > "%WK%\%VER%.json"

powershell -noprofile -noninteractive -command ^
 Get-Content -Path "%WK%\%VER%.json" ^| ^
 ConvertFrom-Json -ErrorAction SilentlyContinue ^| ^
 ForEach-Object { echo $_.text[0].id $_.text[0].name_all } > "%WK%\%VER%.latest"

call :latest m$next_id m$next_name
if not "%m$name%"=="%m$next_name%" goto main_gather
if not defined FORCE goto already_at_latest
if not defined REFRESH goto main_downloaded

:main_gather
set "m$name=%m$next_name%"
set "m$id=%m$next_id%"

echo [1;36m[ID][0;36m%ROOTSITE%/%m$id%[1;30m ...[0m
curl "%ROOTSITE%/%m$id%" | findstr n_downlink > "%WK%\%VER%.xml"

powershell -noprofile -noninteractive -command ^
  Select-Xml -Path "%WK%\%VER%.xml" -XPath "//iframe" ^| ^
  Select -ExpandProperty Node ^| ^
  Select -ExpandProperty src > "%WK%\%VER%.downlink"
  
<"%WK%\%VER%.downlink" set /p m$downlink=
echo [1;36m[Downlink][0;36m%ROOTSITE%%m$downlink%[1;30m ...[0m
curl "%ROOTSITE%%m$downlink%" > "%WK%\%VER%.iframe"

set "m$ajaxm="
for /f "tokens=3 delims=, " %%i in ('type "%WK%\%VER%.iframe" ^| findstr /C:"url :"') do (
    call :capture "%%~i" m$ajaxm || goto main_ivar
)

:main_ivar
call :ivar wp_sign
call :ivar ajaxdata
call :ivar kdns

echo [1;36m[Ajaxm][0;36m%ROOTSITE%%m$ajaxm%[1;30m ...[0m
curl ^"%ROOTSITE%%m$ajaxm%^" ^
  -H ^"accept: application/json, text/javascript, */*^" ^
  -H ^"accept-language: zh-CN,zh;q=0.9,en;q=0.8,en-GB;q=0.7,en-US;q=0.6,fr;q=0.5,zh-TW;q=0.4^" ^
  -H ^"cache-control: no-cache^" ^
  -H ^"content-type: application/x-www-form-urlencoded^" ^
  -H ^"origin: %ROOTSITE%^" ^
  -H ^"pragma: no-cache^" ^
  -H ^"referer: %ROOTSITE%%m$downlink%^" ^
  -H ^"sec-ch-ua: ^\^"Chromium^\^";v=^\^"142^\^", ^\^"Microsoft Edge^\^";v=^\^"142^\^", ^\^"Not_A Brand^\^";v=^\^"99^\^"^" ^
  -H ^"sec-fetch-dest: empty^" ^
  -H ^"sec-fetch-mode: cors^" ^
  -H ^"sec-fetch-site: same-origin^" ^
  -H ^"user-agent: Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36 Edg/142.0.0.0^" ^
  -H ^"x-requested-with: XMLHttpRequest^" ^
  --data-raw ^"action=downprocess^&websignkey=%ivar$ajaxdata%^&signs=%ivar$ajaxdata%^&sign=%ivar$wp_sign%^&websign=^&kd=%ivar$kdns%^&ves=1^" > "%WK%\%VER%.wp.json"
  
powershell -noprofile -noninteractive -command ^
 Get-Content -Path "%WK%\%VER%.wp.json" ^| ^
 ConvertFrom-Json -ErrorAction SilentlyContinue ^| ^
 ForEach-Object { echo $_.dom $_.url } > "%WK%\%VER%.jackpot"

set "m$dom=" & set "m$url="
for /f "tokens=* delims=" %%i in (%WK%\%VER%.jackpot) do (
    call :capture "%%~i" m$dom m$url
)

echo [1;36m[File][0;36m%m$dom%/file/%m$url%[1;30m ...[0m
curl "%m$dom%/file/%m$url%" ^
  -H ^"accept: text/html,application/xhtml+xml,application/xml;q=0.9,image/avif,image/webp,image/apng,*/*;q=0.8,application/signed-exchange;v=b3;q=0.7^" ^
  -H ^"accept-language: zh-CN,zh;q=0.9,en;q=0.8,en-GB;q=0.7,en-US;q=0.6,fr;q=0.5,zh-TW;q=0.4^" ^
  -H ^"sec-ch-ua: ^\^"Chromium^\^";v=^\^"142^\^", ^\^"Microsoft Edge^\^";v=^\^"142^\^", ^\^"Not_A Brand^\^";v=^\^"99^\^"^" ^
  -H ^"sec-fetch-dest: document^" ^
  -H ^"sec-fetch-mode: navigate^" ^
  -H ^"sec-fetch-site: none^" ^
  -H ^"sec-fetch-user: ?1^" ^
  -H ^"upgrade-insecure-requests: 1^" ^
  -H ^"user-agent: Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36 Edg/142.0.0.0^" -L -o "%WK%\Interface.%VER%.zip"


:main_downloaded
7z x -aoa -y "%WK%\Interface.%VER%.zip" -o"%WK%\Interface.%VER%"
set "main$opts="
if not exist "%WOW%\%m$tar%\Interface\AddOns\.opts" goto main_downloaded_robocopy
<"%WOW%\%m$tar%\Interface\AddOns\.opts" set /p main$opts=
:main_downloaded_robocopy
robocopy /E /MOVE "%WK%\Interface.%VER%\Interface\AddOns" "%WOW%\%m$tar%\Interface\AddOns" %main$opts%
rd /s /q "%WK%\Interface.%VER%\Interface\AddOns" >nul 2>&1
exit /b 0

REM ----------------------------------------------------------------------------------

:ivar
call set "ivar$%~1="
set "ivar$name=%~1"
for /f "eol= tokens=4 delims=; " %%i in ('type "%WK%\%VER%.iframe" ^| findstr /C:"var %ivar$name%"') do (
    call :capture "%%~i" ivar$%~1 || goto :eof
)
goto :eof

:latest
call set "%~1="
call set "%~2="
for /f "tokens=* delims=" %%i in (%WK%\%VER%.latest) do (
    call :capture "%%~i" "%~1" "%~2"
)
goto :eof

:data
call set "data$%~1="
set "data$name=%~1"
for /f "eol=, tokens=2 delims=:," %%i in ('type "%WK%\%VER%.html" ^| findstr %data$name%^':') do (
    call :capture "%%~i" data$%~1 || goto :eof
)
goto :eof

:capture
set "c$v=%~1" & shift
:capture_v
if "%~1"=="" exit /b 1
call set "c$t=%%%~1%%"
if not defined c$t call set "%~1=%c$v%" & call :unquote "%~1" "'" & goto :eof
shift & goto capture_v

:unquote
call set "unquote$v=%%%~1%%"
set "unquote$mark=%~2"
if not defined unquote$mark set "unquote$mark='"
if "%unquote$v:~0,1%"=="%unquote$mark%" set "unquote$v=%unquote$v:~1%"
if "%unquote$v:~-1%"=="%unquote$mark%" set "unquote$v=%unquote$v:~0,-1%"
call set "%~1=%unquote$v%"
goto :eof

REM ----------------------------------------------------------------------------------

:not_installed
echo The requested version [35m%VER%[0m is not installed at
echo [1;30m-- [1;36m%WOW%\%m$tar%[0m 
exit /b 1

:already_at_latest
echo The requested version [35m%VER%[0m is already in sync with [1;32m%m$name%[0m 
exit /b 0