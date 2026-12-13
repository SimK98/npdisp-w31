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
if exist DDK03\NPDISPDD.DLL del DDK03\NPDISPDD.DLL
if exist DDK03\NPDISPDD.DLL goto failed_build
echo Compiling npdispdd.c
cl /nologo /O1 /W3 /Zl /c /FoDDK03\npdispdd.obj npdispdd.c
if errorlevel 1 goto failed_build
echo Compiling NPDISPDD.RCV
rc /r /fo DDK03\NPDISPDD.res NPDISPDD.RCV
if errorlevel 1 goto failed_build
echo Linking NPDISPDD.DLL
link /nologo /DLL /NODEFAULTLIB /ENTRY:DllMain@12 /BASE:0xA1000000 /LARGEADDRESSAWARE /FIXED:NO /SUBSYSTEM:WINDOWS,4.0 /SECTION:.text,ERS /SECTION:.rdata,RS /SECTION:.data,RWS /SECTION:.bss,RWS /SECTION:.npddshr,RWS /DEF:NPDISPDD.DEF /OUT:DDK03\NPDISPDD.DLL DDK03\npdispdd.obj DDK03\NPDISPDD.res

if errorlevel 1 goto failed_build
if not exist DDK03\NPDISPDD.DLL goto failed_build
echo Build complete: DDK03\NPDISPDD.DLL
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
