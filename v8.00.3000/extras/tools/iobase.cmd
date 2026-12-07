@echo off
setlocal EnableExtensions DisableDelayedExpansion
set "SOURCE_DIRS=bios dev dos inc lang"
pushd "%~dp0..\.."
if errorlevel 1 goto entry_failed
if not exist extras\build mkdir extras\build
mkdir extras\build\io-image.lock 2>nul
if errorlevel 1 (
    echo ERROR: Build lock exists. Check for a running build before removing it.
    popd
    goto entry_failed
)
call :build
set "RESULT=%errorlevel%"
rmdir extras\build\io-image.lock
popd
echo Build finished with exit code %RESULT%. Review the output above.
pause
exit /b %RESULT%
:entry_failed
pause
exit /b 1

:build
set "ROOT=%CD%"
set "TARGETS=%ROOT%\extras\baselines\targets"
set "STAGE=%ROOT%\extras\build\io-%RANDOM%-%RANDOM%"
mkdir "%STAGE%"
if errorlevel 1 exit /b 1
set "TEMP=%STAGE%"
set "TMP=%STAGE%"
set "HASHLOG=%STAGE%\hash.tmp"
set "HASH_COUNT=0"
set "BASE_COMMIT=0e557eb928f84339d1718c82e15fbfe163526aa8"
set "BASE=%STAGE%\v7.10.1998"
set "SE=%STAGE%\v7.10.2222"
set "SUPPORT=%BASE%\extras\tools\dosbuild"
set "C6=O:\repos.external\ms-dos-archaeology\v6.0\c6ers\tools6"
echo Build directory: %STAGE%
echo [1/5] Extracting the frozen source and checking historical tools...
git -C "%ROOT%\.." archive --format=tar --output="%STAGE%\base.tar" %BASE_COMMIT% v7.10.1998/bios v7.10.1998/dos v7.10.1998/inc v7.10.1998/lang v7.10.1998/extras/tools v7.10.1998/extras/resources v7.10.2222/bios v7.10.2222/inc v7.10.2222/lang
if errorlevel 1 goto failed
tar -xf "%STAGE%\base.tar" -C "%STAGE%"
if errorlevel 1 goto failed
call "%SUPPORT%\host-tools.cmd"
if errorlevel 1 goto failed
call :check "%DOSBOX%" "%DOSBOX_SHA256%"
if errorlevel 1 goto failed
call :check "%TARGETS%\IO.SYS" "e587b10cb2239ce76675a79b7ee25daf44435a0feff2bd51fc962d865eb959b3"
if errorlevel 1 goto failed
mkdir "%STAGE%\tools" "%STAGE%\include" "%STAGE%\lib"
if errorlevel 1 goto failed
xcopy "%C6%\include" "%STAGE%\include\" /E /I /Q /Y >nul
if errorlevel 1 goto failed
copy /b "%C6%\lib\slibce.lib" "%STAGE%\lib\slibce.lib" >nul
if errorlevel 1 goto failed
for /f "usebackq tokens=1,2,3 delims=|" %%A in ("%SUPPORT%\tools.lst") do (
    call :tool "%%A" "%%B" "%%C"
    if errorlevel 1 goto failed
)
set "SOURCE_DATE_EPOCH=%RUNNER_EPOCH%"
gcc -O2 "%BASE%\extras\tools\isolated_tool_runner.c" -o "%STAGE%\runner.exe" -luser32 > "%STAGE%\gcc.log" 2>&1
if errorlevel 1 goto failed
call :check "%STAGE%\runner.exe" "%RUNNER_SHA256%"
if errorlevel 1 goto failed
echo [tools] Compiling cmencode...
gcc -O2 -Wall -Wextra -Werror "%ROOT%\extras\tools\cmencode.c" -o "%STAGE%\cmencode.exe" >> "%STAGE%\gcc.log" 2>&1
if errorlevel 1 goto failed
echo [2/5] Snapshotting and staging source inputs...
call :snapshot "%STAGE%\inputs-before.txt"
if errorlevel 1 goto failed
for %%D in (bios dos inc lang) do (
    xcopy "%BASE%\%%D" "%STAGE%\%%D\" /E /I /Q /Y >nul
    if errorlevel 1 goto failed
    if exist "%SE%\%%D\" (
        xcopy "%SE%\%%D" "%STAGE%\%%D\" /E /I /Q /Y >nul
        if errorlevel 1 goto failed
    )
)
for %%N in (tools.ini nosrv.bat) do copy /b "%SUPPORT%\%%N" "%STAGE%\tools\%%N" >nul
mkdir "%STAGE%\messages" "%STAGE%\crtlib" "%STAGE%\crt" "%STAGE%\out"
if errorlevel 1 goto failed
echo [3/5] Staging the Windows Me source overlay...
for %%D in (%SOURCE_DIRS%) do (
    if exist "%ROOT%\%%D\" (
        xcopy "%ROOT%\%%D" "%STAGE%\%%D\" /E /I /Q /Y >nul
        if errorlevel 1 goto failed
    )
)
copy /b "%STAGE%\lang\usa\messages\usa-ms-dos.msg" "%STAGE%\messages\USA.MSG" >nul
if errorlevel 1 goto failed
echo [4/5] Building the BIOS, DOS, HIMEM and loader...
echo [tools] Compiling resobj...
gcc -O2 -Wall -Wextra -Werror "%ROOT%\extras\tools\resobj.c" -o "%STAGE%\resobj.exe" >> "%STAGE%\gcc.log" 2>&1
if errorlevel 1 goto failed
echo Assembling the startup bitmap resource...
"%STAGE%\resobj.exe" "%STAGE%\bios\logo.bmp" "%STAGE%\bios\logo.obj"
if errorlevel 1 goto failed
echo Linking Windows Me IO.SYS...
call :phase bios "%ROOT%\extras\tools"
if errorlevel 1 goto failed
call :snapshot "%STAGE%\inputs-after.txt"
if errorlevel 1 goto failed
fc /b "%STAGE%\inputs-before.txt" "%STAGE%\inputs-after.txt" > "%STAGE%\inputs-compare.log"
if errorlevel 1 goto failed
echo [5/5] Verifying and publishing IO.SYS and MSDOS.SYS...
call :pack_image
if errorlevel 1 goto failed
echo PASS: IO.SYS and MSDOS.SYS built, compared and published. > "%STAGE%\result.txt"
echo Image build directory: %STAGE%
exit /b 0

:pack_image
echo Compressing the linked BIOS and DOS payload...
"%STAGE%\cmencode.exe" --pack "%STAGE%\bios\MSBIO.BIN" "%STAGE%\bios\MSLOAD.EXE" "%STAGE%\bios\MSCM.EXE" "%STAGE%\out\IO.SYS"
if errorlevel 1 exit /b 1
rem Windows Me keeps the DOS kernel in IO.SYS. MSDOS.SYS is a text marker.
set "DOS_MARKER=; "
> "%STAGE%\out\MSDOS.SYS" echo(%DOS_MARKER%
if errorlevel 1 exit /b 1
echo Comparing IO.SYS and MSDOS.SYS with the OAK boot disk...
for %%N in (IO.SYS MSDOS.SYS) do (
    call :verify_image %%N
    if errorlevel 1 exit /b 1
)
if not exist "%ROOT%\extras\assets" mkdir "%ROOT%\extras\assets"
for %%N in (IO.SYS MSDOS.SYS) do (
    copy /b /y "%STAGE%\out\%%N" "%ROOT%\extras\assets\%%N.new" >nul
    if errorlevel 1 exit /b 1
)
for %%N in (IO.SYS MSDOS.SYS) do (
    move /y "%ROOT%\extras\assets\%%N.new" "%ROOT%\extras\assets\%%N" >nul
    if errorlevel 1 exit /b 1
)
exit /b 0

:verify_image
fc /b "%STAGE%\out\%~1" "%TARGETS%\%~1" > "%STAGE%\%~1.compare.log"
if errorlevel 1 (
    echo %~1 differs. Inspect %STAGE%\%~1.compare.log
    exit /b 1
)
call :hash "%STAGE%\out\%~1"
if errorlevel 1 exit /b 1
>> "%STAGE%\outputs.sha256" echo %DIGEST%  %~1
echo %~1: MATCH
exit /b 0

:phase
set "PHASE_DIR=%SUPPORT%"
if not "%~2"=="" set "PHASE_DIR=%~2"
copy /b /y "%PHASE_DIR%\%~1.bat" "%STAGE%\build.bat" >nul
if errorlevel 1 exit /b 1
if exist "%STAGE%\BUILD.OK" del /q "%STAGE%\BUILD.OK"
if exist "%STAGE%\BUILD.OK" exit /b 1
> "%STAGE%\build.conf" (
    echo [sdl]
    echo fullscreen=false
    echo [dosbox]
    echo memsize=16
    echo [cpu]
    echo cycles=max
    echo [autoexec]
    echo mount c "%STAGE%"
    echo c:
    echo build.bat
)
> "%STAGE%\progress.txt" echo Starting %~1
"%STAGE%\runner.exe" "%DOSBOX%" "%STAGE%" "\"%DOSBOX%\" -noconsole -conf \"%STAGE%\build.conf\""
if errorlevel 1 exit /b 1
copy /y "%STAGE%\host.log" "%STAGE%\%~1-host.log" >nul
findstr /x /c:"PASS " /c:"PASS" "%STAGE%\BUILD.OK" >nul 2>&1
exit /b %errorlevel%

:hash
set /a HASH_COUNT+=1 >nul
set /a "HASH_STEP=HASH_COUNT%%25" >nul
if %HASH_STEP%==0 echo [check %HASH_COUNT%] %~1
set "DIGEST="
certutil -hashfile "%~1" SHA256 > "%HASHLOG%" 2>&1
if errorlevel 1 exit /b 1
for /f "usebackq skip=1 delims=" %%H in ("%HASHLOG%") do if not defined DIGEST set "DIGEST=%%H"
if not defined DIGEST exit /b 1
set "DIGEST=%DIGEST: =%"
exit /b 0
:check
call :hash "%~1"
if errorlevel 1 exit /b 1
if /i "%DIGEST%"=="%~2" exit /b 0
echo ERROR: Hash mismatch: %~1
exit /b 1
:tool
set "TOOL_SOURCE=%~2"
set "TOOL_SOURCE=%TOOL_SOURCE:O:\repos.hobby\ms-dos-archaeology=O:\repos.external\ms-dos-archaeology%"
call :check "%TOOL_SOURCE%" "%~3"
if errorlevel 1 exit /b 1
copy /b "%TOOL_SOURCE%" "%STAGE%\tools\%~1" >nul
exit /b %errorlevel%
:snapshot
set "SNAPSHOT=%~1"
type nul > "%SNAPSHOT%"
for %%F in ("%STAGE%\base.tar" "%TARGETS%\IO.SYS" "%TARGETS%\MSDOS.SYS" "%ROOT%\extras\tools\cmencode.c" "%ROOT%\extras\tools\bios.bat" "%ROOT%\extras\tools\resobj.c" "%~f0") do (
    call :record "%%~fF"
    if errorlevel 1 exit /b 1
)
for %%D in (%SOURCE_DIRS%) do (
    if exist "%ROOT%\%%D\" (
        call :record_tree "%ROOT%\%%D"
        if errorlevel 1 exit /b 1
    )
)
exit /b 0
:record_tree
for /r "%~1" %%F in (*) do (
    call :record "%%~fF"
    if errorlevel 1 exit /b 1
)
exit /b 0
:record
call :hash "%~1"
if errorlevel 1 exit /b 1
>> "%SNAPSHOT%" echo %DIGEST%  "%~1"
exit /b %errorlevel%
:failed
echo FAIL: inspect logs in this directory. > "%STAGE%\result.txt"
echo ERROR: Build failed. Logs: %STAGE%
exit /b 1
