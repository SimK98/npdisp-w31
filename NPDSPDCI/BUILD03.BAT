@echo off
rem Build with Server 2003 SP1 DDK 16-bit tools. Use DOS 8.3 paths.
setlocal enableextensions
if not defined DDK03 set DDK03=Z:\WINDDK\37901830
set PATH=%DDK03%\bin\bin16;%SystemRoot%\system32;%SystemRoot%
set INCLUDE=%DDK03%\inc\inc16
set LIB=%DDK03%\lib\lib16
set CL=
set LINK=
for %%F in (cl.exe link16.exe rc.exe rcpp.exe winstub.exe) do if not exist "%DDK03%\bin\bin16\%%F" goto missing
for %%F in (libw.lib mlibcew.lib oldnames.lib) do if not exist "%LIB%\%%F" goto missing
pushd "%~dp0"
if errorlevel 1 goto fail
if not exist DDK03\nul mkdir DDK03
if not exist DDK03\nul goto failed_build
if exist DDK03\NPDSPDCI.EXE del DDK03\NPDSPDCI.EXE
if exist DDK03\NPDSPDCI.EXE goto failed_build
echo Compiling NPDSPDCI.C
cl /nologo /W3 /AM /O1 /D NDEBUG /GA /c /FoDDK03\NPDSPDCI.OBJ NPDSPDCI.C
if errorlevel 1 goto failed_build
echo Compiling NPDSPDCI.RC
rc -D NDEBUG -v -r -fo DDK03\NPDSPDCI.RES NPDSPDCI.RC
if errorlevel 1 goto failed_build
if not exist DDK03\NPDSPDCI.RES goto failed_build
copy /b /y "%DDK03%\bin\bin16\WINSTUB.EXE" DDK03\WINSTUB.EXE >nul
if errorlevel 1 goto failed_build
pushd DDK03
if errorlevel 1 goto failed_build
>LINK03.RSP echo NPDSPDCI.OBJ
>>LINK03.RSP echo NPDSPDCI.EXE
>>LINK03.RSP echo NPDSPDCI.MAP
>>LINK03.RSP echo oldnames+libw+mlibcew
>>LINK03.RSP echo ..\NPDSPDCI.DEF
echo Linking NPDSPDCI.EXE
link16 /NOLOGO /NOD /PACKC:61440 /STACK:10240 /ALIGN:16 /ONERROR:NOEXE @LINK03.RSP
if errorlevel 1 goto failed_link
if not exist NPDSPDCI.EXE goto failed_link
echo Binding NPDSPDCI.RES
rc -v -30 NPDSPDCI.RES NPDSPDCI.EXE
if errorlevel 1 goto failed_link
popd
echo Build complete: DDK03\NPDSPDCI.EXE
popd
endlocal
exit /b 0
:failed_link
popd
:failed_build
popd
:fail
echo Build failed. See the error above.
endlocal
exit /b 1
:missing
echo ERROR: Required DDK 16-bit tool or library missing in %DDK03%.
endlocal
exit /b 1
