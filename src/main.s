        include "src/hardware.i"
        section refined,code
        xdef Start,DemoLoop,ChipBase

; Relocatable AmigaDOS executable with owned graphics and optional stereo DMA.
Start:
        movem.l d2-d7/a2-a6,-(sp)
        move.l  ABSEXECBASE.w,a6
        lea     GraphicsName(pc),a1
        moveq   #0,d0
        jsr     OpenLibrary(a6)
        move.l  d0,GraphicsBase
        beq.w   NoLibrary
        move.l  #ChipSize,d0
        move.l  #MEMF_CHIP_CLEAR,d1
        jsr     AllocMem(a6)
        move.l  d0,ChipBase
        beq.w   NoMemory
        move.l  d0,a5
        bsr.w   SetupGraphics
        bsr.w   InitMotion

        move.l  GraphicsBase,a6
        jsr     OwnBlitter(a6)
        jsr     WaitBlit(a6)
        move.w  DMACONR,d0
        andi.w  #DMA_OWNED,d0
        move.w  d0,SavedDisplayDMA
        move.l  GfxView(a6),SavedView
        move.l  GfxLOF(a6),SavedLOF
        suba.l  a1,a1
        jsr     LoadView(a6)
        jsr     WaitTOF(a6)
        jsr     WaitTOF(a6)
        move.l  ABSEXECBASE.w,a6
        jsr     Forbid(a6)
        bsr.w   ReserveAudio
        move.l  GraphicsBase,a6
        move.w  #DMA_DISPLAY,DMACON
        move.l  a5,GfxLOF(a6)
        move.l  a5,COP1LC
        clr.w   COPJMP1
        move.w  #$8000+DMA_OWNED,DMACON
        bsr.w   StartSample

DemoLoop:
        bsr.w   WaitFrame
        btst    #6,CIAA_PRA             ; active-low left button
        beq.s   LeaveDemo
        bsr.w   MoveSprites
        ; Sprite DMA sees updates immediately, whereas the Copper fetches
        ; the next frame's pan pointers. Keep that historical visual phase
        ; at half speed by delaying the first pan step one additional field.
        tst.b   PanStarted
        bne.s   .pan
        st      PanStarted
        bra.s   .panReady
.pan:
        bsr.w   PanPlayfield
.panReady:
        bsr.w   SetBitplanePointers
        eori.b  #1,MotionHalf
        bra.s   DemoLoop

LeaveDemo:
        bsr.w   StopSample
        ; Remove all DMA paths to owned memory before freeing it.
        move.w  #DMA_DISPLAY,DMACON
        move.l  GraphicsBase,a6
        move.l  SavedLOF,GfxLOF(a6)
        move.l  GfxCopInit(a6),d0
        move.l  d0,COP1LC
        move.l  d0,COP2LC
        clr.w   COPJMP1
        move.l  SavedView,a1
        jsr     LoadView(a6)
        move.w  SavedDisplayDMA,d0
        btst    #9,d0
        bne.s   .restore
        move.w  #DMA_MASTER,DMACON
.restore:
        ori.w   #$8000,d0
        move.w  d0,DMACON
        move.l  ABSEXECBASE.w,a6
        jsr     Permit(a6)
        move.l  GraphicsBase,a6
        jsr     WaitTOF(a6)
        jsr     WaitTOF(a6)
        jsr     DisownBlitter(a6)
        move.l  ABSEXECBASE.w,a6
        move.l  ChipBase,a1
        move.l  #ChipSize,d0
        jsr     FreeMem(a6)
        clr.l   ChipBase
        moveq   #0,d7
        bra.s   CloseGraphics
NoMemory:
        moveq   #20,d7
CloseGraphics:
        move.l  ABSEXECBASE.w,a6
        move.l  GraphicsBase,a1
        jsr     CloseLibrary(a6)
        move.l  d7,d0
        bra.s   Return
NoLibrary:
        moveq   #20,d0
Return:
        movem.l (sp)+,d2-d7/a2-a6
        rts

WaitFrame:
        ; Cross the wrap of the ninth vertical counter bit, not a PAL-only line.
.high:
        btst    #0,VPOSR+1
        beq.s   .high
.low:
        btst    #0,VPOSR+1
        bne.s   .low
        rts

GraphicsName:
        dc.b    "graphics.library",0
        even
        include "src/display.s"
        include "src/motion.s"
        include "src/audio.s"

        section state,data
GraphicsBase:    dc.l 0
ChipBase:        dc.l 0
SavedView:       dc.l 0
SavedLOF:        dc.l 0
SavedDisplayDMA: dc.w 0
PlaneOffset:     dc.w 0
PanX:            dc.w 0
PanY:            dc.w 0
MotionTicks:     dc.w 0
MotionStep:      dc.w 0
YCursor:         dc.l 0
XCursor:         dc.l 0
YRepeat:         dc.l 0
XRepeat:         dc.l 0
LeftCursor:      dc.l 0
RightCursor:     dc.l 0
MotionHalf:      dc.b 0
PanStarted:      dc.b 0
PanHalf:         dc.b 0
PanRemainderX:   dc.b 0
PanRemainderY:   dc.b 0
LeftPositions:   dcb.b SpriteRecords,$40
RightPositions:  dcb.b SpriteRecords,$cc
        even

        include "src/display-data.i"
        include "src/motion-data.i"

        section media,data_c
Playfield:
        incbin "assets/display/playfield-plane-1.bin"
        incbin "assets/display/playfield-plane-2.bin"
        incbin "assets/display/playfield-plane-3.bin"
PlayfieldEnd:
        ifne PlayfieldEnd-Playfield-3*PlaneBytes
        fail "Playfield asset sizes do not match the DMA layout"
        endc
        dcb.b $1000,0                  ; pad the final plane for the historical pan limits
OriginalSample:  incbin "assets/audio/original-pcm.s8"
SampleEnd:
        ifne SampleEnd-OriginalSample-SAMPLE_WORDS*2
        fail "Original sample length does not match the DMA word count"
        endc
        even

        section audio_state,bss
AudioPort:       ds.b 34
AudioRequest:    ds.b IOA_SIZE
SavedAudioINT:   ds.w 1
SavedAudioADK:   ds.w 1
AudioReserved:   ds.b 1
        even
