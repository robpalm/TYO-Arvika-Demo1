InitMotion:
        lea     PanSchedule,a0
        move.l  (a0)+,YRepeat
        move.l  #PanCurveC,XRepeat     ; original initial repeat, before the schedule advances
        move.l  YRepeat,YCursor
        move.l  #PanInitialX,XCursor
        move.l  #SpriteMotion,LeftCursor
        move.l  #SpriteMotionRightStart,RightCursor
        rts

PanPlayfield:
        move.l  YCursor,a0
        cmpi.b  #$aa,(a0)
        bne.s   .readY
        move.l  YRepeat,a0
.readY:
        move.b  (a0)+,d0
        move.l  a0,YCursor
        move.l  XCursor,a0
        cmpi.b  #$aa,(a0)
        bne.s   .readX
        move.l  XRepeat,a0
.readX:
        move.b  (a0)+,d1
        move.l  a0,XCursor

        ; Positive X advances through 16 phases before moving a fetch word.
        lea     CopperFine-CopperTemplate+3(a5),a0
        tst.b   d1
        beq.s   .vertical
        bmi.s   .left
.right:
        cmpi.w  #320,PanX
        beq.s   .vertical
        tst.b   (a0)
        bne.s   .checkRight
        addq.w  #2,PlaneOffset
        move.b  #$10,(a0)
.checkRight:
        subi.b  #$11,(a0)
        addq.w  #1,PanX
        subq.b  #1,d1
        bne.s   .right
        bra.s   .vertical
.left:
        tst.w   PanX
        beq.s   .vertical
        cmpi.b  #$ff,(a0)
        bne.s   .checkLeft
        subq.w  #2,PlaneOffset
        move.b  #$ef,(a0)
.checkLeft:
        addi.b  #$11,(a0)
        subq.w  #1,PanX
        addq.b  #1,d1
        bne.s   .left

.vertical:
        tst.b   d0
        beq.s   .schedule
        bmi.s   .up
.down:
        cmpi.w  #256,PanY
        beq.s   .schedule
        addi.w  #RowBytes,PlaneOffset
        addq.w  #1,PanY
        subq.b  #1,d0
        bne.s   .down
        bra.s   .schedule
.up:
        tst.w   PanY
        beq.s   .schedule
        subi.w  #RowBytes,PlaneOffset
        subq.w  #1,PanY
        addq.b  #1,d0
        bne.s   .up

.schedule:
        addq.w  #1,MotionTicks
        cmpi.w  #100,MotionTicks
        bne.s   .done
        clr.w   MotionTicks
        lea     PanSchedule,a0
        move.w  MotionStep,d0
        move.l  (a0,d0.w),YRepeat
        move.l  4(a0,d0.w),XRepeat
        addq.w  #8,d0
        andi.w  #$003f,d0              ; eight pairs of two longwords
        move.w  d0,MotionStep
.done:
        rts

MoveSprites:
        lea     ChipLeftEven(a5),a0
        lea     ChipLeftOdd(a5),a1
        lea     LeftCursor,a2
        bsr.s   MoveSpriteColumn
        lea     ChipRightEven(a5),a0
        lea     ChipRightOdd(a5),a1
        lea     RightCursor,a2

MoveSpriteColumn:
        ; Shift existing positions down one glyph; keep the DMA terminator zero.
        adda.w  #(SpriteRecords-2)*SpriteStride+1,a0
        adda.w  #(SpriteRecords-2)*SpriteStride+1,a1
        moveq   #SpriteRecords-2,d1
.shift:
        move.b  (a0),SpriteStride(a0)
        move.b  (a1),SpriteStride(a1)
        suba.w  #SpriteStride,a0
        suba.w  #SpriteStride,a1
        dbf     d1,.shift
        move.l  (a2),a3
        move.b  (a3)+,d0
        add.b   d0,SpriteStride(a0)
        add.b   d0,SpriteStride(a1)
        cmpi.b  #$aa,(a3)
        bne.s   .save
        lea     SpriteMotion,a3
.save:
        move.l  a3,(a2)
        rts
