SetupGraphics:
        lea     CopperTemplate,a0
        move.l  a5,a1
        move.w  #(CopperTemplateEnd-CopperTemplate)/4-1,d0
.list:
        move.l  (a0)+,(a1)+
        dbf     d0,.list
        lea     ChipLeftEven(a5),a1
        move.l  a1,d0
        lea     CopperSprites-CopperTemplate(a5),a0
        bsr.w   WriteCopperPointer
        lea     ChipLeftOdd(a5),a1
        move.l  a1,d0
        addq.l  #8,a0
        bsr.w   WriteCopperPointer
        lea     ChipRightEven(a5),a1
        move.l  a1,d0
        addq.l  #8,a0
        bsr.w   WriteCopperPointer
        lea     ChipRightOdd(a5),a1
        move.l  a1,d0
        addq.l  #8,a0
        bsr.w   WriteCopperPointer
        lea     ChipCopper2(a5),a1
        move.l  a1,d0
        lea     CopperChain-CopperTemplate(a5),a0
        bsr.w   WriteCopperPointer
        bsr.w   SetBitplanePointers
        bsr.w   BuildCopperRamp

        lea     EvenSprites,a0
        lea     ChipLeftEven(a5),a1
        moveq   #$40,d1
        bsr.s   InitSpriteStream
        lea     OddSprites,a0
        lea     ChipLeftOdd(a5),a1
        moveq   #$40,d1
        bsr.s   InitSpriteStream
        lea     EvenSprites,a0
        lea     ChipRightEven(a5),a1
        move.w  #$cc,d1
        bsr.s   InitSpriteStream
        lea     OddSprites,a0
        lea     ChipRightOdd(a5),a1
        move.w  #$cc,d1

InitSpriteStream:
        move.w  #SpriteBytes/4-1,d0
        move.l  a1,a2
.copy:
        move.l  (a0)+,(a1)+
        dbf     d0,.copy
        moveq   #$25,d2                ; original vertical start
        moveq   #SpriteRecords-1,d0
.records:
        move.b  d2,(a2)
        move.b  d1,1(a2)
        move.w  d2,d3
        addi.w  #16,d3
        move.b  d3,2(a2)
        moveq   #0,d4
        btst    #8,d2
        sne     d4
        andi.b  #4,d4                  ; VSTART high bit
        btst    #8,d3
        beq.s   .flags
        ori.b   #2,d4                  ; VSTOP high bit
.flags:
        ori.b   #$80,d4                ; paired sprites supply four planes
        move.b  d4,3(a2)
        adda.w  #SpriteStride,a2
        addi.w  #18,d2
        dbf     d0,.records
        rts

BuildCopperRamp:
        lea     ChipCopper2(a5),a0
        lea     RampColors,a1
        move.w  #$10e1,d1
        move.w  #RampLines-1,d0
.line:
        move.w  d1,(a0)+
        move.w  #$fffe,(a0)+
        move.w  #$018a,(a0)+
        move.w  (a1)+,(a0)+
        move.w  #$018c,(a0)+
        move.w  (a1)+,(a0)+
        move.w  #$018e,(a0)+
        move.w  (a1)+,(a0)+
        addi.w  #$0100,d1
        dbf     d0,.line
        move.l  #$fffffffe,(a0)
        rts

SetBitplanePointers:
        lea     CopperPlanes-CopperTemplate(a5),a0
        lea     Playfield,a1
        moveq   #0,d1
        move.w  PlaneOffset,d1
        adda.l  d1,a1
        moveq   #2,d1
.next:
        move.l  a1,d0
        bsr.s   WriteCopperPointer
        adda.l  #PlaneBytes,a1
        addq.l  #8,a0
        dbf     d1,.next
        rts

WriteCopperPointer:
        move.w  d0,6(a0)
        swap    d0
        move.w  d0,2(a0)
        rts
