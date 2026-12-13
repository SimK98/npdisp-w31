@echo off
rem Build with Server 2003 SP1 DDK x86 tools. No NMAKE required.
setlocal enableextensions
if not defined DDK03 set DDK03=Z:\WINDDK\37901830
set PATH=%DDK03%\bin\x86;%SystemRoot%\system32;%SystemRoot%
set INCLUDE=%DDK03%\inc\wxp;%DDK03%\inc\crt
set LIB=%DDK03%\lib\crt\i386;%DDK03%\lib\wxp\i386
set CL=
set _CL_=
set LINK=
set _LINK_=
for %%F in (cl.exe link.exe rc.exe) do if not exist "%DDK03%\bin\x86\%%F" goto missing
if not exist "%DDK03%\inc\crt\stddef.h" goto missing
pushd "%~dp0"
if errorlevel 1 goto fail
if not exist DDK03\nul mkdir DDK03
if not exist DDK03\nul goto failed_build
if exist DDK03\npogl32.dll del DDK03\npogl32.dll
if exist DDK03\npogl32.dll goto failed_build
echo Compiling npogl32.c
cl /nologo /O1 /W3 /MT /c /FoDDK03\npogl32.obj npogl32.c
if errorlevel 1 goto failed_build
echo Compiling NPOGL32.RCV
rc /r /fo DDK03\npogl32.res NPOGL32.RCV
if errorlevel 1 goto failed_build
echo Linking npogl32.dll
link /nologo /DLL /BASE:0xA2000000 /LARGEADDRESSAWARE /FIXED:NO /SUBSYSTEM:WINDOWS,4.0 /DEF:npogl32.def /OUT:DDK03\npogl32.dll DDK03\npogl32.obj DDK03\npogl32.res kernel32.lib user32.lib gdi32.lib bufferoverflowU.lib

if errorlevel 1 goto failed_build
if not exist DDK03\npogl32.dll goto failed_build
echo Build complete: DDK03\npogl32.dll
popd
endlocal
exit /b 0
:failed_build
popd
:fail
echo Build failed. See the error above.
endlocal
exit /b 1
:missing
echo ERROR: Required DDK x86 tools or CRT headers missing in %DDK03%.
endlocal
exit /b 1
