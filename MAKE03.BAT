@echo off
rem Build NPDISP16 using Server 2003 SP1 DDK.
rem Run under Windows NT/2000 or later (cmd.exe with extensions).
rem Optional overrides: DDK03, MAPSYMEXE.
rem Use DOS 8.3 paths without spaces for the DDK and source tree.
rem Server 2003 SP1 DDKでビルドできる版です 
rem DDKはDOS互換名の場所にインストールしてください。1234.5678みたいな場所はエラーになる場合があります。 
rem DDK03=Z:\WINDDK\37901830 はDDKのインストールパスです。適当に書き換えてください。
setlocal enableextensions
if not defined DDK03 set DDK03=Z:\WINDDK\37901830
set PATH=%DDK03%\bin\bin16;%SystemRoot%\system32;%SystemRoot%
set INCLUDE=%DDK03%\inc\inc16
set LIB=%DDK03%\lib\lib16
set MASM=-DJAPAN -DPC_9800 -DDBCS_VERT
set DBCS=JAPAN
set LINK=

for %%F in (masm.exe link16.exe rc.exe rcpp.exe) do if not exist "%DDK03%\bin\bin16\%%F" goto missing_tool
if not exist "%DDK03%\inc\inc16\CMACROS.INC" goto missing_inc03
if not exist "%DDK03%\inc\inc16\WINDOWS.H" goto missing_inc03
if not exist "%LIB%\LIBW.LIB" goto missing_lib

pushd "%~dp0"
if errorlevel 1 goto failed
if not exist N_OBJ\NPDISP.DEF goto failed_root
if not exist N_OBJ\DDK03\nul mkdir N_OBJ\DDK03
if not exist N_OBJ\DDK03\win30\nul mkdir N_OBJ\DDK03\win30
pushd N_OBJ\DDK03
if errorlevel 1 goto failed_root

rem Always rebuild; keep the original N_OBJ files intact.
for %%F in (NPDISP.DRV NPDISP.MAP NPDISP.SYM DISPLAY.SYM DISPLAY.MAP 12_RES.RES 16_RES.RES win30\NPDISP.DRV win30\NPDISP.MAP) do if exist %%F del %%F
if exist NPDISP.DRV goto failed_build
if exist win30\NPDISP.DRV goto failed_build
if exist 12_RES.res goto failed_build
if exist 16_RES.res goto failed_build

rem Original link order, original MASM 5.x options.
for %%F in (npdisp bitblt bmc_main charwdth colorinf control) do (
    call :assemble %%F
    if errorlevel 1 goto failed_build
)
for %%F in (cursor disable discreen enable enum fb) do (
    call :assemble %%F
    if errorlevel 1 goto failed_build
)
for %%F in (output pixel robject scanlr setmode svscreen) do (
    call :assemble %%F
    if errorlevel 1 goto failed_build
)
for %%F in (textout sswitch int2f sblt setpal getpal) do (
    call :assemble %%F
    if errorlevel 1 goto failed_build
)
for %%F in (setpalt getpalt updcol selbmp bmpbits sdib) do (
    call :assemble %%F
    if errorlevel 1 goto failed_build
)

rem Compile resources from their source directories.
copy /y ..\NPDISP.RCV ..\..\12_RES\DISPLAY.RCV >nul
if errorlevel 1 goto failed_build
pushd ..\..\12_RES
if errorlevel 1 goto failed_build
echo Compiling 12_RES.rc
rc -DDBCS -DJAPAN -v -r -fo ..\N_OBJ\DDK03\12_RES.res 12_RES.rc
set RCERR=%ERRORLEVEL%
echo RC exit code: %RCERR%
if not "%RCERR%"=="0" goto failed_res
if not exist ..\N_OBJ\DDK03\12_RES.res goto missing_res12
popd
pushd ..\..\16_RES
if errorlevel 1 goto failed_build
echo Compiling 16_RES.rc
rc -DDBCS -DJAPAN -v -r -fo ..\N_OBJ\DDK03\16_RES.res 16_RES.rc
set RCERR=%ERRORLEVEL%
echo RC exit code: %RCERR%
if not "%RCERR%"=="0" goto failed_res
if not exist ..\N_OBJ\DDK03\16_RES.res goto missing_res16
popd

rem Create LINK16 response files (same object order and DEF as original).
> LINK03.RSP echo npdisp.obj bitblt.obj bmc_main.obj charwdth.obj colorinf.obj control.obj+
>> LINK03.RSP echo cursor.obj disable.obj discreen.obj enable.obj enum.obj fb.obj+
>> LINK03.RSP echo output.obj pixel.obj robject.obj scanlr.obj setmode.obj svscreen.obj+
>> LINK03.RSP echo textout.obj sswitch.obj int2f.obj sblt.obj setpal.obj getpal.obj+
>> LINK03.RSP echo setpalt.obj getpalt.obj updcol.obj selbmp.obj bmpbits.obj sdib.obj
>> LINK03.RSP echo NPDISP.drv
>> LINK03.RSP echo NPDISP.map
>> LINK03.RSP echo libw
>> LINK03.RSP echo ..\NPDISP.DEF
> LINK30.RSP echo npdisp.obj bitblt.obj bmc_main.obj charwdth.obj colorinf.obj control.obj+
>> LINK30.RSP echo cursor.obj disable.obj discreen.obj enable.obj enum.obj fb.obj+
>> LINK30.RSP echo output.obj pixel.obj robject.obj scanlr.obj setmode.obj svscreen.obj+
>> LINK30.RSP echo textout.obj sswitch.obj int2f.obj sblt.obj setpal.obj getpal.obj+
>> LINK30.RSP echo setpalt.obj getpalt.obj updcol.obj selbmp.obj bmpbits.obj sdib.obj
>> LINK30.RSP echo win30\NPDISP.drv
>> LINK30.RSP echo win30\NPDISP.map
>> LINK30.RSP echo libw
>> LINK30.RSP echo ..\NPDISP.DEF

echo Linking NPDISP.DRV
link16 /NOE/NOD/LI/MAP/AL:16 @LINK03.RSP
if errorlevel 1 goto failed_build
if not exist NPDISP.DRV goto failed_build
echo Binding 12_RES.res to NPDISP.DRV
rc -v -b -30 12_RES.res NPDISP.DRV
set RCERR=%ERRORLEVEL%
echo RC exit code: %RCERR%
if not "%RCERR%"=="0" goto failed_build
echo Linking win30\NPDISP.DRV
link16 /NOE/NOD/LI/MAP/AL:16 @LINK30.RSP
if errorlevel 1 goto failed_build
if not exist win30\NPDISP.DRV goto failed_build
echo Binding 16_RES.res to win30\NPDISP.DRV
rc -v -b -30 16_RES.res win30\NPDISP.DRV
set RCERR=%ERRORLEVEL%
echo RC exit code: %RCERR%
if not "%RCERR%"=="0" goto failed_build

rem MAPSYM is optional. Set MAPSYMEXE to its full path if needed.
if not defined MAPSYMEXE goto built
if not exist "%MAPSYMEXE%" goto no_mapsym
copy /y NPDISP.MAP DISPLAY.MAP >nul
if errorlevel 1 goto no_mapsym
"%MAPSYMEXE%" /n display
if errorlevel 1 goto no_mapsym
if not exist DISPLAY.SYM goto no_mapsym
ren DISPLAY.SYM NPDISP.SYM
if errorlevel 1 goto no_mapsym
goto built
:no_mapsym
echo WARNING: MAPSYM not available or failed. MAP files are retained.
:built
popd
echo Build complete:
echo   N_OBJ\DDK03\NPDISP.DRV
echo   N_OBJ\DDK03\win30\NPDISP.DRV
popd
endlocal
exit /b 0

:assemble
echo Assembling %1.asm
if exist %1.obj del %1.obj
if exist %1.obj exit /b 1
masm -ML -W2 -T -I. -I..\.. ..\..\%1.asm,%1.obj;
if errorlevel 1 exit /b 1
if not exist %1.obj exit /b 1
exit /b 0

:missing_res12
echo ERROR: RC did not create 12_RES.res in N_OBJ\DDK03.
goto failed_res
:missing_res16
echo ERROR: RC did not create 16_RES.res in N_OBJ\DDK03.
:failed_res
popd
:failed_build
popd
:failed_root
popd
:failed
echo Build failed. See the stage and error information above.
endlocal
exit /b 1

:missing_tool
echo ERROR: Required 16-bit tool missing in %DDK03%\bin\bin16
endlocal
exit /b 1
:missing_inc03
echo ERROR: CMACROS.INC or WINDOWS.H missing in %DDK03%\inc\inc16
endlocal
exit /b 1
:missing_lib
echo ERROR: LIBW.LIB missing in %LIB%
endlocal
exit /b 1
