.286p

.xlist
include WINDEFS.INC
include CMACROS.INC
include NPDISP.INC
.list

VDD = 000Ah
MINIVDD_SVC_BASE_OFFSET	= 80h
VDD_GET_DISPLAY_CONFIG = 85h

externFP  GetPrivateProfileString
externFP  GetPrivateProfileInt
externFP  GetExePtr
externFP  GetVersion
externFP  GetModuleHandle
externFP  GetProcAddress
externFP  LockSegment
externFP  UnlockSegment
externFP  GetModuleFileName
externFP  LoadLibrary
externFP  FreeLibrary

sBegin	Data

PUBLIC npdisp_request
npdisp_request	db	100	DUP(?)
PUBLIC npdisp_retValue
npdisp_retValue	dd	?
PUBLIC npdisp_bmpinfo
npdisp_bmpinfo	db	1160	DUP(?)
PUBLIC npdisp_dcibuf
npdisp_dcibuf	db	96	DUP(?)

; DirectDraw HALのコールバックテーブル。DriverInitが32bit側の入口を設定する。
PUBLIC npdisp_ddCallbacks
npdisp_ddCallbacks	db	48	DUP(0)
PUBLIC npdisp_ddSurfaceCallbacks
npdisp_ddSurfaceCallbacks	db	64	DUP(0)
; パレットアクセラレーション未使用時も、DirectDrawへサイズだけを設定したテーブルを渡す。
PUBLIC npdisp_ddPaletteCallbacks
npdisp_ddPaletteCallbacks	db	16	DUP(0)
; DDHALINFOは固定共有Dataセグメントに置き、np21/wが内容を設定する。
; DDNEWCALLBACKFNSで受け取ったlpSetInfoへControlから渡す。
PUBLIC npdisp_ddHalInfo
npdisp_ddHalInfo	db	460	DUP(0)
; EnumDisplayModes用のモード表。最大128個を確保し、np21/wが内容と現在モードを設定する。
PUBLIC npdisp_ddModeInfo
npdisp_ddModeInfo	db	(36 * 128)	DUP(0)
; DirectDraw FourCC code list. Protocol v14 keeps this immediately after the fixed mode table.
PUBLIC npdisp_ddFourCC
npdisp_ddFourCC	dd	0
; DirectDrawの固定オフスクリーン領域を示すビデオメモリヒープ情報。
PUBLIC npdisp_ddVidMem
npdisp_ddVidMem	db	24	DUP(0)
; protocol v15以降のDD32 bridge descriptor。DDHALINFOのD3D fieldをscratchに使用しない。
PUBLIC npdisp_ddBridgeInfo
npdisp_ddBridgeInfo	db	80	DUP(0)
PUBLIC npdisp_d3dGlobalDriverData
; D3D global dataとtexture format領域
npdisp_d3dGlobalDriverData	db	1920	DUP(0)
PUBLIC npdisp_d3dHalCallbacks
npdisp_d3dHalCallbacks	db	140	DUP(0)
PUBLIC npdisp_ddSetInfo
npdisp_ddSetInfo	dd	0
PUBLIC npdisp_ddHInstance
npdisp_ddHInstance	dw	0

PUBLIC g_isStdMode
g_isStdMode     db  0

PUBLIC g_cfgLoaded
g_cfgLoaded     db  0

PUBLIC g_isWin9x
g_isWin9x       db  0
g_isWin30       db  0
g_gdiPatchState db 0
g_gdiDeleteAddr dd 0
g_gdiPatternAddr dd 0
g_gdiModuleName db "GDI",0
g_gdiPatchPin dw 0
g_gdiPatchModule dw 0
g_gdiPatchStep dw 0
g_gdiPatchValue dw 0
g_gdiPatchLoadedModule dw 0
g_gdiPatchPath db 260 dup(0)

; Win9xのDCIから参照できるVRAM用プロテクトモードセレクタ。
PUBLIC npdisp_vramSelector
npdisp_vramSelector dw  0
; DirectDrawサーフェスのアドレスを維持するため、VRAMのDPMIマッピングはReEnable後も再利用する。
PUBLIC npdisp_vramLinearAddr
npdisp_vramLinearAddr dd 0

szSystemIni		db	"system.ini",0
szBootDesc      db  'boot.description',0
szAspect        db  'aspect',0

szDrvSect       db  'npdisp.drv',0
szWidth         db  'width',0
szHeight        db  'height',0
szColors        db  'bpp',0

; default aspect
szAspectDef     db  '100,0,0',0

; work buffer
aspectBuf       db  32 dup (0)

; public g_DpiX, g_DpiY, g_ScreenWidth, g_ScreenHeight, g_bpp
g_DpiX          dw  96
g_DpiY          dw  96
g_ScreenWidth   dw  640
g_ScreenHeight  dw  480
g_bpp     		dw  4

NPDISP_REQUEST_Init struc
npdr_init_version   		dw	?
npdr_init_funcOrder 		dw	?
npdr_init_returnCode		dw	?
npdr_init_reserved  		dw	? ; NPDISP_VERSION = 8 or later: VRAM selector on Win9x
npdr_init_dpiX				dw	?
npdr_init_dpiY				dw	?
npdr_init_width				dw	?
npdr_init_height			dw	?
npdr_init_bpp				dw	?
npdr_init_win9x				dw	? ; NPDISP_VERSION = 4 以降 
npdr_init_bmpinfo			dd	? ; NPDISP_VERSION = 5 以降 
npdr_init_beginAccess		dd	? ; NPDISP_VERSION = 5 以降 
npdr_init_endAccess			dd	? ; NPDISP_VERSION = 5 以降 
npdr_init_dcibuf			dd	? ; NPDISP_VERSION = 5 以降 
npdr_init_dciBeginAccess	dd	? ; NPDISP_VERSION = 5 以降 
npdr_init_dciEndAccess		dd	? ; NPDISP_VERSION = 5 以降 
npdr_init_dciDestroySurface	dd	? ; NPDISP_VERSION = 5 以降 
npdr_init_vramLinearAddr	dd	? ; NPDISP_VERSION = 5 以降 
npdr_init_vramPhysicalAddr	dd	? ; NPDISP_VERSION = 5 以降 
npdr_init_ddCallbacksAddr		dd	? ; NPDISP_VERSION = 6 or later
npdr_init_ddSurfaceCallbacksAddr	dd	? ; NPDISP_VERSION = 6 or later
npdr_init_ddHalInfoAddr			dd	? ; NPDISP_VERSION = 7 or later
npdr_init_ddModeInfoAddr		dd	? ; NPDISP_VERSION = 9 or later
npdr_init_ddPaletteCallbacksAddr	dd	? ; NPDISP_VERSION = 10 or later
npdr_init_ddVidMemAddr			dd	? ; NPDISP_VERSION = 12 or later
npdr_init_ddBridgeInfoAddr		dd	? ; NPDISP_VERSION = 15 or later
npdr_init_d3dGlobalDriverDataAddr	dd	? ; NPDISP_VERSION = 15 or later
npdr_init_d3dHalCallbacksAddr		dd	? ; NPDISP_VERSION = 15 or later
NPDISP_REQUEST_Init ends

; for Win9x
PUBLIC VDDEntryPoint
VDDEntryPoint	dd	0
PUBLIC OurVMHandle
OurVMHandle		dw	0

NPDISP_DISPLAYINFO  struc
diHdrSize				dw  ?
diInfoFlags				dw  ?
diDevNodeHandle			dd  ?
diDriverName			db  16 dup(?)
diXRes					dw  ?
diYRes					dw  ?
diDPI					dw  ?
diPlanes				db  ?
diBpp					db  ?
diRefreshRateMax		dw  ?
diRefreshRateMin		dw  ?
diLowHorz				dw  ?
diHighHorz				dw  ?
diLowVert				dw  ?
diHighVert				dw  ?
diMonitorDevNodeHandle	dd  ?
diHorzSyncPolarity		db  ?
diVertSyncPolarity		db  ?
NPDISP_DISPLAYINFO ends

sEnd	Data

sBegin	Code
assumes cs,Code
assumes ds,Data
assumes es,nothing

;-----------------------------------------------------------------------
; DriverInit
;
; Windows display driver initialization.  Called at driver load time.
; Entry:
;       CX = size of heap
;       DI = module handle
;       DS = automatic data segment
;       ES:SI = address of command line (not used)
;-----------------------------------------------------------------------
cProc   DriverInit,<FAR,PUBLIC,WIN>,<si,di>
cBegin
	; Win16 DriverInitで渡されるモジュールハンドルを保持する。
	mov		npdisp_ddHInstance,di
	;push	_TEXT
	;call	GlobalSmartPageLock

	; Win3.0判定
	mov		g_isWin30,0
	call	GetVersion
	cmp		ax,0003h
	jne		.WinVersionDone
	mov		g_isWin30,1
.WinVersionDone:

	mov		ax,1600h
	int		2fh
	test	al, 7fh
	jnz		.is_EM_Win
	mov		g_isStdMode,1
	jmp		.NoVDDApi

.is_EM_Win:
	; Win3.0ではWin9x用VDDの検出をしない
	cmp		g_isWin30,0
	jne		.NoVDDApi
	mov     ax,1684h ; INT 2Fh GET DEVICE API ENTRY POINT
	mov     bx,VDD ; VDDのVxD ID
	int     2fh ; VDDのAPI Entry Point
	mov     ax,es
	or      ax,di
	jz      .NoVDDApi ; VDDがとれなければWin3.1
	
	mov     word ptr VDDEntryPoint,di
	mov     word ptr VDDEntryPoint+2,es
	mov     ax,1683h
	int     2fh
	mov     OurVMHandle,bx
	
	mov		g_isWin9x,1

	; ファイル上はWindows 3.x互換のまま、Win9xではロード済みNEヘッダの
	; expected Windows versionを4.00へ上げてDirectDraw対応ドライバとして公開する。
	push	es
	push	npdisp_ddHInstance
	call	GetExePtr
	or		ax,ax
	jz		short .NoWin9xHeaderPatch
	mov		es,ax
	cmp		word ptr es:[003eh],0400h
	jae		short .NoWin9xHeaderPatch
	mov		word ptr es:[003eh],0400h
.NoWin9xHeaderPatch:
	pop		es

.NoVDDApi:

	call far ptr SendNPDispInitialize
	
    mov     ax,1                    ;initialization successful.
cEnd

Align 16
cProc	BeginAccess, <PUBLIC, FAR>
;	parmD	lpDevice
;	parmW	Left
;	parmW	Top
;	parmW	Right
;	parmW	Bottom
;	parmW	Flags
cBegin <nogen>
    push bp
    mov  bp,sp
    mov bx, 0fefeh
    mov cx, 0504eh
    mov dx, 07e9h
    mov al, 'F'
    out dx, al
    pop bp
    ret 14
cEnd <nogen>
Align 16
cProc	EndAccess, <PUBLIC, FAR>
;	parmD	lpDevice
;	parmW	Flags
cBegin <nogen>
    push bp
    mov  bp,sp
    mov bx, 0feffh
    mov cx, 0504eh
    mov dx, 07e9h
    mov al, 'F'
    out dx, al
    pop bp
    ret 6
cEnd <nogen>

Align 16
cProc	DCIBeginAccess, <PUBLIC, FAR>
;        parmD	lpDevice
;        parmD	lpRect
cBegin <nogen>
    push bp
    mov  bp,sp
    mov bx, 0fe00h
    mov cx, 0504eh
    mov dx, 07e9h
    mov al, 'F'
    out dx, al
    pop bp
    ret 8
cEnd <nogen>
Align 16
cProc	DCIEndAccess, <PUBLIC, FAR>
;        parmD	lpDevice
cBegin <nogen>
    push bp
    mov  bp,sp
    mov bx, 0fe01h
    mov cx, 0504eh
    mov dx, 07e9h
    mov al, 'F'
    out dx, al
    pop bp
    ret 4
cEnd <nogen>
Align 16
cProc	DCIDestroySurface, <PUBLIC, FAR>
;        parmD	lpDevice
cBegin <nogen>
    push bp
    mov  bp,sp
    mov bx, 0fe02h
    mov cx, 0504eh
    mov dx, 07e9h
    mov al, 'F'
    out dx, al
    pop bp
    ret 4
cEnd <nogen>

; DirectDraw終了時にlpSetInfoの保持状態を破棄する。
Align 16
cProc	DDDestroyDriver, <PUBLIC, FAR>
;        parmD lpData
cBegin <nogen>
    push bp
    mov  bp,sp
    push si
    push ds
    push es
    mov  ax, SEG npdisp_ddSetInfo
    mov  ds, ax
    les  si, DWORD PTR ss:[bp+6]
    mov  ax, es
    or   ax, si
    jz   .dddestroy_done
    mov  WORD PTR es:[si+4], 0
    mov  WORD PTR es:[si+6], 0
.dddestroy_done:
    mov  WORD PTR npdisp_ddSetInfo, 0
    mov  WORD PTR npdisp_ddSetInfo+2, 0
    pop  es
    pop  ds
    pop  si
    mov  ax, 1
    xor  dx, dx
    pop  bp
    ret  4
cEnd <nogen>


; GDIのエクスポートからコードセレクタを得る。
; 成功後はGDI破棄までセグメントをロックしたままにする。
public SendNPDispGDIPatch
SendNPDispGDIPatch proc far
    pushf
    push ax
    push bx
    push cx
    push dx
    push si
    push di
    push ds
    push es
    cmp g_gdiPatchState, 0
    je .startPatch
    jmp .patchDone
.startPatch:
    mov g_gdiPatchState, 1          ; 再入防止
    xor bx,bx
    call GdiPatchCommand
    cmp ax,NPDISP_GDIPATCH_CAPABLE
    je .getModule
    jmp .patchDone                  ; 非対応の旧ホストならなにもしない
.getModule:
    mov g_gdiPatchStep,0101h
    mov g_gdiPatchModule,0
    mov g_gdiPatchLoadedModule,0
    push ds
    push OFFSET g_gdiModuleName
    call GetModuleHandle
    mov g_gdiPatchValue,ax
    or ax,ax
    jnz .getDelete
    jmp .patchRetry
.getDelete:
    mov si,ax
    mov g_gdiPatchStep,0102h
    push si
    push 0
    push 69                        ; GDI.DeleteObject
    call GetProcAddress
    mov g_gdiPatchValue,dx
    or dx,dx
    jnz .patchCheck1
    jmp .patchRetry
.patchCheck1:
    mov WORD PTR g_gdiDeleteAddr,ax
    mov WORD PTR g_gdiDeleteAddr+2,dx
    mov g_gdiPatchStep,0103h
    push dx
    call LockSegment
    mov g_gdiPatchValue,ax
    or ax,ax
    jnz .patchCheck2
    jmp .patchRetry
.patchCheck2:
    ; Win3.0ではDDB非対応のため内部DDB生成リーク修正不要
    cmp g_isWin30,0
    je .getPattern
    mov WORD PTR g_gdiPatternAddr,0
    mov WORD PTR g_gdiPatternAddr+2,0
    jmp .patchCheck5
.getPattern:
    mov g_gdiPatchStep,0104h
    push si
    push 0
    push 60                        ; GDI.CreatePatternBrush
    call GetProcAddress
    mov g_gdiPatchValue,dx
    or dx,dx
    jnz .patchCheck3
    jmp .unlockMain
.patchCheck3:
    mov WORD PTR g_gdiPatternAddr,ax
    mov WORD PTR g_gdiPatternAddr+2,dx
    ; 同じセレクタなら既にロック済みなのでそのまま進む
    cmp dx,WORD PTR g_gdiDeleteAddr+2
    je .patchCheck5
    mov g_gdiPatchStep,0106h
    push dx
    call LockSegment
    mov g_gdiPatchValue,ax
    or ax,ax
    jnz .patchCheck5
    jmp .unlockMain
.patchCheck5:
    ; GetExePtrでNEモジュールハンドルを取得して比較
    mov g_gdiPatchStep,0107h
    push npdisp_ddHInstance
    call GetExePtr
    mov g_gdiPatchValue,ax
    or ax,ax
    jnz .getSelfPath
    jmp .unlockPattern
.getSelfPath:
    mov g_gdiPatchModule,ax
    mov g_gdiPatchStep,0108h
    push ax
    push ds
    push OFFSET g_gdiPatchPath
    push 260
    call GetModuleFileName
    mov g_gdiPatchValue,ax
    or ax,ax
    jnz .patchCheck9
    jmp .unlockPattern
.patchCheck9:
    mov g_gdiPatchStep,0109h
    cmp ax,259
    jb .patchCheck10
    jmp .unlockPattern
.patchCheck10:
    mov g_gdiPatchStep,010Ah
    push ds
    push OFFSET g_gdiPatchPath
    call LoadLibrary
    mov g_gdiPatchValue,ax
    cmp ax,32
    ja .patchCheck11
    jmp .unlockPattern
.patchCheck11:
    mov g_gdiPatchPin,ax
    mov g_gdiPatchStep,010Bh
    push ax
    call GetExePtr
    mov g_gdiPatchValue,ax
    mov g_gdiPatchLoadedModule,ax
    cmp ax,g_gdiPatchModule
    je .applyPatch
    jmp .releasePin
.applyPatch:
    ; スワップされているページをゲスト自身の読み出しで常駐させる
    mov g_gdiPatchStep,010Ch
    mov ax,WORD PTR g_gdiDeleteAddr+2
    call GdiPatchTouchCode
    mov g_gdiPatchValue,ax
    or ax,ax
    jnz .patchCheck6
    jmp .releasePin
.patchCheck6:
    mov ax,WORD PTR g_gdiPatternAddr+2
    or ax,ax
    je .patchCheck7
    ; 同じセレクタなら常駐確認も済んでいる
    cmp ax,WORD PTR g_gdiDeleteAddr+2
    je .patchCheck7
    mov g_gdiPatchStep,010Dh
    call GdiPatchTouchCode
    mov g_gdiPatchValue,ax
    or ax,ax
    jnz .patchCheck7
    jmp .releasePin
.patchCheck7:
    ; 補助コード領域も常駐させる
    mov g_gdiPatchStep,010Eh
    mov ax,cs
    call GdiPatchTouchCode
    mov g_gdiPatchValue,ax
    or ax,ax
    jnz .patchCheck8
    jmp .releasePin
.patchCheck8:
    mov bx,1
    call GdiPatchCommand
    ; 応答の成否によらずセグメントロックと参照は保持しておく
    jmp short .patchDone
.releasePin:
    push g_gdiPatchPin
    call FreeLibrary
    mov g_gdiPatchPin,0
.unlockPattern:
    mov ax,WORD PTR g_gdiPatternAddr+2
    or ax,ax
    je .unlockMain
    ; 同じセレクタを二重にアンロックしない
    cmp ax,WORD PTR g_gdiDeleteAddr+2
    je .unlockMain
    push ax
    call UnlockSegment
.unlockMain:
    push WORD PTR g_gdiDeleteAddr+2
    call UnlockSegment
.patchRetry:
    ; 対応ホストに準備失敗の段階とAPIの戻り値を通知する
    mov bx,g_gdiPatchStep
    call GdiPatchCommand
    mov g_gdiPatchState,0          ; 再入防止解除
.patchDone:
    pop es
    pop ds
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    popf
    retf
SendNPDispGDIPatch endp

; AX=コードセレクタ、AX=1なら読出し成功　非コードや非presentは拒否
GdiPatchTouchCode proc near
    push es
    push bx
    push cx
    lar bx,ax
    jnz .touchFail
    and bx,09a00h
    cmp bx,09a00h
    jne .touchFail
    lsl cx,ax
    jnz .touchFail
    mov es,ax
    xor bx,bx
.touchPage:
    mov al,es:[bx]
    add bx,1000h
    jc .touchLast
    cmp bx,cx
    jbe .touchPage
.touchLast:
    mov bx,cx
    mov al,es:[bx]
    mov ax,1
    jmp short .touchEnd
.touchFail:
    xor ax,ax
.touchEnd:
    pop cx
    pop bx
    pop es
    ret
GdiPatchTouchCode endp

; BX=0:機能照会、BX=1:適用要求、0101h～010Eh:準備失敗。AX=ホストからの応答
GdiPatchCommand proc near
    EnterCrit
    mov WORD PTR npdisp_request,NPDISP_VERSION
    mov WORD PTR npdisp_request+2,NPDISP_FUNCORDER_GDIPATCH
    mov WORD PTR npdisp_request+4,0
    mov WORD PTR npdisp_request+6,bx
    mov ax,WORD PTR g_gdiDeleteAddr
    mov WORD PTR npdisp_request+8,ax
    mov ax,WORD PTR g_gdiDeleteAddr+2
    mov WORD PTR npdisp_request+10,ax
    mov ax,WORD PTR g_gdiPatternAddr
    mov WORD PTR npdisp_request+12,ax
    mov ax,WORD PTR g_gdiPatternAddr+2
    mov WORD PTR npdisp_request+14,ax
    mov ax,OFFSET GdiBrushNotifySlot
    mov WORD PTR npdisp_request+16,ax
    mov ax,cs
    mov WORD PTR npdisp_request+18,ax
    mov ax,g_gdiPatchValue
    mov WORD PTR npdisp_request+20,ax
    mov ax,npdisp_ddHInstance
    mov WORD PTR npdisp_request+22,ax
    mov ax,g_gdiPatchModule
    mov WORD PTR npdisp_request+24,ax
    mov ax,g_gdiPatchLoadedModule
    mov WORD PTR npdisp_request+26,ax
    mov dx,07e8h
    mov ax,OFFSET npdisp_request
    out dx,al
    mov al,ah
    out dx,al
    mov ax,SEG npdisp_request
    out dx,al
    mov al,ah
    out dx,al
    mov dx,07e9h
    mov al,'N'
    out dx,al
    mov al,'P'
    out dx,al
    mov al,'2'
    out dx,al
    mov al,'1'
    out dx,al
    LeaveCrit
    mov ax,WORD PTR npdisp_request+4
    ret
GdiPatchCommand endp

; ホストがパッチ補助コードを書き込む予約領域
ALIGN 16
GdiBrushNotifySlot label byte
    db 256 dup(0cch)

public	SendNPDispInitialize
SendNPDispInitialize proc far

	push ax
	push dx
	
	call far ptr LoadDisplaySettingsFromSystemIni
	
	; protocol v8以降ではreservedにWin9x用VRAMセレクタを渡す。
	mov WORD PTR npdisp_request.npdr_init_reserved, 0

	; Win9xならVDDから取得 
	cmp g_isWin9x, 1
	jne .loadSettingsEnd
	call far ptr LoadDisplaySettingsFromVDD
.loadSettingsEnd:
	
;NPDISP_REQUEST_Init struc
;npdr_init_version   		dw	?
;npdr_init_funcOrder 		dw	?
;npdr_init_returnCode		dw	?
;npdr_init_reserved  		dw	?
;npdr_init_dpiX				dw	?
;npdr_init_dpiY				dw	?
;npdr_init_width			dw	?
;npdr_init_height			dw	?
;npdr_init_bpp				dw	?
;npdr_init_win9x			dw	? ; NPDISP_VERSION = 4 以降 
;npdr_init_bmpinfo			dd	? ; NPDISP_VERSION = 5 以降 
;npdr_init_beginAccess		dd	? ; NPDISP_VERSION = 5 以降 
;npdr_init_endAccess		dd	? ; NPDISP_VERSION = 5 以降 
;npdr_init_dcibuf			dd	? ; NPDISP_VERSION = 5 以降 
;npdr_init_dciBeginAccess	dd	? ; NPDISP_VERSION = 5 以降 
;npdr_init_dciEndAccess		dd	? ; NPDISP_VERSION = 5 以降 
;npdr_init_dciDestroySurface	dd	? ; NPDISP_VERSION = 5 以降 
;npdr_init_vramLinearAddr	dd	? ; NPDISP_VERSION = 5 以降 
;npdr_init_vramPhysicalAddr	dd	? ; NPDISP_VERSION = 5 以降 
;npdr_init_ddCallbacksAddr		dd	? ; NPDISP_VERSION = 6以降
;npdr_init_ddSurfaceCallbacksAddr	dd	? ; NPDISP_VERSION = 6以降
;npdr_init_ddHalInfoAddr			dd	? ; NPDISP_VERSION = 7以降
;npdr_init_ddModeInfoAddr		dd	? ; NPDISP_VERSION = 9以降
;NPDISP_REQUEST_Init ends

	push bx
	push cx
	push dx
	push si
	push di
	mov bx, NPDISP_VRAMADDR_H
	mov cx, NPDISP_VRAMADDR_L
    mov WORD PTR npdisp_request.npdr_init_vramPhysicalAddr, cx
    mov WORD PTR npdisp_request.npdr_init_vramPhysicalAddr+2, bx

    ; ReEnableでサーフェスアドレスが変わらないよう、256MiBのVRAM領域は一度だけマップする。
    mov bx, WORD PTR npdisp_vramLinearAddr+2
    mov cx, WORD PTR npdisp_vramLinearAddr
    mov ax, bx
    or  ax, cx
    jnz .vramMapReady

	mov ax, 0800h
	mov bx, NPDISP_VRAMADDR_H
	mov cx, NPDISP_VRAMADDR_L
	mov si, NPDISP_VRAMSIZE_H
	mov di, NPDISP_VRAMSIZE_L
	int 31h
    jnc .vramMapMapped
    jmp .vramMapFailed
.vramMapMapped:
    mov WORD PTR npdisp_vramLinearAddr, cx
    mov WORD PTR npdisp_vramLinearAddr+2, bx
.vramMapReady:
    mov WORD PTR npdisp_request.npdr_init_vramLinearAddr, cx
    mov WORD PTR npdisp_request.npdr_init_vramLinearAddr+2, bx

    ; 32bit HAL用のlinear mappingに加え、Win9xのDCIから参照するLDTセレクタを用意する。
    cmp g_isWin9x, 1
    je  .vramSelectorSetup
    jmp .vramSelectorDone
.vramSelectorSetup:

    push bx                         ; mapped linear base high word
    push cx                         ; mapped linear base low word
    mov bx, npdisp_vramSelector
    or  bx, bx
    jnz .vramSelectorHave
    mov ax, 0000h                   ; DPMI: Allocate LDT Descriptors
    mov cx, 1
    int 31h
    jc  .vramSelectorAllocFailed
    mov bx, ax
    mov npdisp_vramSelector, bx
.vramSelectorHave:
    pop dx                          ; linear base low word
    pop cx                          ; linear base high word
    mov ax, 0007h                   ; DPMI: Set Segment Base Address
    int 31h
    jc  .vramSelectorSetupFailed
    mov ax, 0008h                   ; DPMI: Set Segment Limit (256 MiB - 1)
    mov cx, 0fffh
    mov dx, 0ffffh
    int 31h
    jc  .vramSelectorSetupFailed
    mov ax, npdisp_vramSelector
    mov npdisp_request.npdr_init_reserved, ax
    jmp .vramSelectorDone

.vramSelectorAllocFailed:
    add sp, 4                       ; discard saved linear base
    jmp .vramSelectorUnavailable
.vramSelectorSetupFailed:
    ; 設定途中で失敗したセレクタは公開しない。
    mov bx, npdisp_vramSelector
    or  bx, bx
    jz  .vramSelectorUnavailable
    mov ax, 0001h                   ; DPMI: Free LDT Descriptor
    int 31h
    mov WORD PTR npdisp_vramSelector, 0
.vramSelectorUnavailable:
    mov WORD PTR npdisp_request.npdr_init_reserved, 0
    jmp .vramSelectorDone

.vramMapFailed:
    mov WORD PTR npdisp_request.npdr_init_vramLinearAddr, 0
    mov WORD PTR npdisp_request.npdr_init_vramLinearAddr+2, 0
    mov WORD PTR npdisp_request.npdr_init_reserved, 0
.vramSelectorDone:
	pop di
	pop si
	pop dx
	pop cx
	pop bx

	EnterCrit
	mov npdisp_request.npdr_init_version, NPDISP_VERSION
	mov npdisp_request.npdr_init_funcOrder, 0
	mov npdisp_request.npdr_init_returnCode, 0ffffh ; あり得ない値にしておく 
	mov ax, g_DpiX
	mov npdisp_request.npdr_init_dpiX, ax
	mov ax, g_DpiY
	mov npdisp_request.npdr_init_dpiY, ax
	mov ax, g_ScreenWidth
	mov npdisp_request.npdr_init_width, ax
	mov ax, g_ScreenHeight
	mov npdisp_request.npdr_init_height, ax
	mov ax, g_bpp
	mov npdisp_request.npdr_init_bpp, ax
	mov al, g_isWin9x
	mov ah, g_isWin30
	mov npdisp_request.npdr_init_win9x, ax
    mov WORD PTR npdisp_request.npdr_init_bmpinfo, OFFSET npdisp_bmpinfo
    mov WORD PTR npdisp_request.npdr_init_bmpinfo+2, SEG npdisp_bmpinfo
    mov WORD PTR npdisp_request.npdr_init_beginAccess, OFFSET BeginAccess
    mov WORD PTR npdisp_request.npdr_init_beginAccess+2, SEG BeginAccess
    mov WORD PTR npdisp_request.npdr_init_endAccess, OFFSET EndAccess
    mov WORD PTR npdisp_request.npdr_init_endAccess+2, SEG EndAccess
    mov WORD PTR npdisp_request.npdr_init_dcibuf, OFFSET npdisp_dcibuf
    mov WORD PTR npdisp_request.npdr_init_dcibuf+2, SEG npdisp_dcibuf
    mov WORD PTR npdisp_request.npdr_init_dciBeginAccess, OFFSET DCIBeginAccess
    mov WORD PTR npdisp_request.npdr_init_dciBeginAccess+2, SEG DCIBeginAccess
    mov WORD PTR npdisp_request.npdr_init_dciEndAccess, OFFSET DCIEndAccess
    mov WORD PTR npdisp_request.npdr_init_dciEndAccess+2, SEG DCIEndAccess
    mov WORD PTR npdisp_request.npdr_init_dciDestroySurface, OFFSET DCIDestroySurface
    mov WORD PTR npdisp_request.npdr_init_dciDestroySurface+2, SEG DCIDestroySurface

    ; DirectDraw使用中のcallback tableはReEnableでも維持する。
    mov ax, WORD PTR npdisp_ddSetInfo
    or  ax, WORD PTR npdisp_ddSetInfo+2
    jz  .ddCallbacksInit
    jmp .ddCallbacksReady
.ddCallbacksInit:

    ; 新しいDirectDrawオブジェクトではcallback tableを全消去し、古いDLLアドレスを残さない。
    push es
    push di
    push cx
    mov ax, ds
    mov es, ax
    xor ax, ax
    cld
    mov di, OFFSET npdisp_ddCallbacks
    mov cx, 24
    rep stosw
    mov di, OFFSET npdisp_ddSurfaceCallbacks
    mov cx, 32
    rep stosw
    mov di, OFFSET npdisp_ddPaletteCallbacks
    mov cx, 8
    rep stosw
    pop cx
    pop di
    pop es

    ; DestroyDriverだけはlpSetInfoの寿命を管理するためWin16側に置く。
    mov WORD PTR npdisp_ddCallbacks, 48
    mov WORD PTR npdisp_ddCallbacks+8, OFFSET DDDestroyDriver
    mov WORD PTR npdisp_ddCallbacks+10, SEG DDDestroyDriver
    mov WORD PTR npdisp_ddSurfaceCallbacks, 64

    ; パレットcallback tableはDriverInitまでサイズだけを設定する。
    mov WORD PTR npdisp_ddPaletteCallbacks, 16
.ddCallbacksReady:

    mov WORD PTR npdisp_request.npdr_init_ddCallbacksAddr, OFFSET npdisp_ddCallbacks
    mov WORD PTR npdisp_request.npdr_init_ddCallbacksAddr+2, SEG npdisp_ddCallbacks
    mov WORD PTR npdisp_request.npdr_init_ddSurfaceCallbacksAddr, OFFSET npdisp_ddSurfaceCallbacks
    mov WORD PTR npdisp_request.npdr_init_ddSurfaceCallbacksAddr+2, SEG npdisp_ddSurfaceCallbacks
    mov WORD PTR npdisp_request.npdr_init_ddHalInfoAddr, OFFSET npdisp_ddHalInfo
    mov WORD PTR npdisp_request.npdr_init_ddHalInfoAddr+2, SEG npdisp_ddHalInfo
    mov WORD PTR npdisp_request.npdr_init_ddModeInfoAddr, OFFSET npdisp_ddModeInfo
    mov WORD PTR npdisp_request.npdr_init_ddModeInfoAddr+2, SEG npdisp_ddModeInfo
    mov WORD PTR npdisp_request.npdr_init_ddPaletteCallbacksAddr, OFFSET npdisp_ddPaletteCallbacks
    mov WORD PTR npdisp_request.npdr_init_ddPaletteCallbacksAddr+2, SEG npdisp_ddPaletteCallbacks
    mov WORD PTR npdisp_request.npdr_init_ddVidMemAddr, OFFSET npdisp_ddVidMem
    mov WORD PTR npdisp_request.npdr_init_ddVidMemAddr+2, SEG npdisp_ddVidMem
    mov WORD PTR npdisp_request.npdr_init_ddBridgeInfoAddr, OFFSET npdisp_ddBridgeInfo
    mov WORD PTR npdisp_request.npdr_init_ddBridgeInfoAddr+2, SEG npdisp_ddBridgeInfo
    mov WORD PTR npdisp_request.npdr_init_d3dGlobalDriverDataAddr, OFFSET npdisp_d3dGlobalDriverData
    mov WORD PTR npdisp_request.npdr_init_d3dGlobalDriverDataAddr+2, SEG npdisp_d3dGlobalDriverData
    mov WORD PTR npdisp_request.npdr_init_d3dHalCallbacksAddr, OFFSET npdisp_d3dHalCallbacks
    mov WORD PTR npdisp_request.npdr_init_d3dHalCallbacksAddr+2, SEG npdisp_d3dHalCallbacks

    mov dx, 07e8h
	mov ax, OFFSET npdisp_request
	out dx, al
	mov al, ah
	out dx, al
	mov ax, SEG npdisp_request
	out dx, al
	mov al, ah
	out dx, al
    mov dx, 07e9h
    mov al, 'N'
    out dx, al
    mov al, 'P'
    out dx, al
    mov al, '2'
    out dx, al
    mov al, '1'
    out dx, al
    LeaveCrit
	pop dx
	pop ax
	
	mov		g_cfgLoaded, 1

	retf
SendNPDispInitialize endp

;-----------------------------------------------------------
; skip_to_next_field
;   DS:SI = current string position
;   moves SI to char after next ',' or to NUL
;-----------------------------------------------------------
skip_to_next_field proc near
.stnf_loop:
    lodsb
    or      al, al
    jz      .stnf_done
    cmp     al, ','
    jne     .stnf_loop
.stnf_done:
    ret
skip_to_next_field endp

;-----------------------------------------------------------
; parse_dec
;   DS:SI = decimal string
;   Parses consecutive decimal digits
;   Returns AX=value
;   SI stops at first non-digit
;-----------------------------------------------------------
parse_dec proc near
    xor     ax, ax            ; result
.pd_loop:
    mov     bl, [si]
    cmp     bl, '0'
    jb      .pd_done
    cmp     bl, '9'
    ja      .pd_done

    ; ax = ax * 10 + (bl - '0')
    mov     dx, ax
    shl     ax, 1             ; x2
    shl     dx, 3             ; x8
    add     ax, dx            ; x10

    xor     bh, bh
    sub     bl, '0'
    add     ax, bx

    inc     si
    jmp     .pd_loop
.pd_done:
    ret
parse_dec endp

;-----------------------------------------------------------
; parse_aspect_string
;   aspectBuf = "AspectXY,LogPixelsX,LogPixelsY"
;   we ignore first field and read 2nd/3rd into g_DpiX/g_DpiY
;-----------------------------------------------------------
parse_aspect_string proc near
    push    ds
    push    si

    ; DS assumed valid for our data segment in display driver context
    mov     si, OFFSET aspectBuf

    ; skip field 1 (AspectXY)
    call    skip_to_next_field

    ; field 2 = LogPixelsX
    call    parse_dec
    mov     g_DpiX, ax

    ; if current char is ',', skip it
    cmp     byte ptr [si], ','
    jne     .parse_y
    inc     si

.parse_y:
    ; field 3 = LogPixelsY
    call    parse_dec
    mov     g_DpiY, ax

    pop     si
    pop     ds
    ret
parse_aspect_string endp

;-----------------------------------------------------------
; LoadDisplaySettingsFromSystemIni
;
; Reads:
;   [boot.description] aspect=100,96,96
;   [npdisp.drv] width=...
;   [npdisp.drv] height=...
;   [npdisp.drv] bpp=...
;-----------------------------------------------------------
LoadDisplaySettingsFromSystemIni proc far

	;---------------------------------------
	; aspect string
	;---------------------------------------
	push	ds
	push	OFFSET szBootDesc       ; lpAppName
	push	ds
	push	OFFSET szAspect         ; lpKeyName
	push	ds
	push	OFFSET szAspectDef      ; lpDefault
	push	ds
	push	OFFSET aspectBuf        ; lpReturnedString
	push	32                      ; nSize
	push	ds
	push	OFFSET szSystemIni      ; lpFileName
	call	GetPrivateProfileString

	call	parse_aspect_string

	;---------------------------------------
	; Width
	;---------------------------------------
	push	ds
	push	OFFSET szDrvSect
	push	ds
	push	OFFSET szWidth
	push	0
	push	ds
	push	OFFSET szSystemIni
	call	GetPrivateProfileInt
	mov		g_ScreenWidth, ax

	;---------------------------------------
	; Height
	;---------------------------------------
	push	ds
	push	OFFSET szDrvSect
	push	ds
	push	OFFSET szHeight
	push	0
	push	ds
	push	OFFSET szSystemIni
	call	GetPrivateProfileInt
	mov		g_ScreenHeight, ax

	;---------------------------------------
	; Colors
	;---------------------------------------
	push	ds
	push	OFFSET szDrvSect
	push	ds
	push	OFFSET szColors
	push	0
	push	ds
	push	OFFSET szSystemIni
	call	GetPrivateProfileInt
	mov		g_bpp, ax

	mov		g_cfgLoaded, 1

.finish:
	retf
LoadDisplaySettingsFromSystemIni endp

cProc	LoadDisplaySettingsFromVDD,<FAR,PUBLIC>
	localV	DispInfo,%(SIZE NPDISP_DISPLAYINFO)
cBegin
.386
	mov	ax,ss
	mov	es,ax
    lea edi, DispInfo              ; DI = offset of DispInfo
	mov	eax, VDD_GET_DISPLAY_CONFIG
	movzx	ebx, OurVMHandle
	mov	cx, size NPDISP_DISPLAYINFO
	call	dword ptr VDDEntryPoint
	
	cmp	eax, VDD_GET_DISPLAY_CONFIG ; eaxが変わらないならVDD_GET_DISPLAY_CONFIG自体がない
	je	.fromvdd_error
	inc	ax ; axが-1なら失敗
	jz	.fromvdd_finish
	
	mov	ax, DispInfo.diXRes
	mov	g_ScreenWidth, ax
	mov	ax, DispInfo.diYRes
	mov	g_ScreenHeight, ax
	xor ax, ax
	mov al, DispInfo.diBpp
	mov	g_bpp, ax
	mov	ax, DispInfo.diDPI
	test ax, ax ; 0でないならDPI指示有効 
	jz	.fromvdd_finish
	
	mov	g_DpiX, ax
	mov	g_DpiY, ax
	
	jmp .fromvdd_finish
	
.fromvdd_error:
	mov		g_isWin9x,0
	
.fromvdd_finish:

cEnd

sEnd	Code

end		DriverInit ; エントリポイントはDriverInit 

