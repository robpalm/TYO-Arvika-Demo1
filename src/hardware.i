ABSEXECBASE    equ     4
DMACONR        equ     $dff002
VPOSR          equ     $dff004
COP1LC         equ     $dff080
COP2LC         equ     $dff084
COPJMP1        equ     $dff088
DMACON         equ     $dff096
CIAA_PRA       equ     $bfe001

OpenLibrary    equ     -552
CloseLibrary   equ     -414
AllocMem       equ     -198
FreeMem        equ     -210
Forbid         equ     -132
Permit         equ     -138
LoadView       equ     -222
WaitBlit       equ     -228
WaitTOF        equ     -270
OwnBlitter     equ     -456
DisownBlitter  equ     -462
GfxView        equ     34
GfxCopInit     equ     38
GfxLOF         equ     50
MEMF_CHIP_CLEAR equ    $10002

DMA_DISPLAY    equ     $01a0           ; bitplanes, Copper, sprites only
DMA_MASTER     equ     $0200
DMA_OWNED      equ     DMA_DISPLAY+DMA_MASTER

; Offsets within the cleared Copper and sprite Chip RAM allocation.
ChipCopper1    equ     $0000
ChipCopper2    equ     $0100
ChipLeftEven   equ     $1700
ChipLeftOdd    equ     $1ac0
ChipRightEven  equ     $1e80
ChipRightOdd   equ     $2240
PlaneBytes     equ     40960
RowBytes       equ     80
SpriteRecords  equ     14
SpriteStride   equ     68
SpriteBytes    equ     SpriteRecords*SpriteStride+4
RampLines      equ     340
ChipSize       equ     $2800
        ifgt ChipCopper2+RampLines*16+4-ChipLeftEven
        fail "Copper ramp overlaps sprites"
        endc
        ifgt ChipRightOdd+SpriteBytes-ChipSize
        fail "Sprite streams exceed the Chip allocation"
        endc

ADKCONR        equ     $dff010
INTENAR        equ     $dff01c
INTENA         equ     $dff09a
INTREQ         equ     $dff09c
ADKCON         equ     $dff09e
AUD0           equ     $dff0a0
AUD1           equ     $dff0b0
AllocSignal    equ     -330
FreeSignal     equ     -336
FindTask       equ     -294
OpenDevice     equ     -444
CloseDevice    equ     -450
