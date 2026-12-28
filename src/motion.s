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
        ; Read one historical delta every two fields. Split each signed
        ; delta into two integer steps, keeping exactly the same endpoint.
        tst.b   PanHalf
        beq.s   .readDeltas
        move.b  PanRemainderY,d0
        move.b  PanRemainderX,d1
        bra.s   .apply
.readDeltas:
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
        move.b  d0,d2
        asr.b   #1,d0
        sub.b   d0,d2
        move.b  d2,PanRemainderY
        move.b  d1,d2
        asr.b   #1,d1
        sub.b   d1,d2
        move.b  d2,PanRemainderX

.apply:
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
        ; The repeat schedule advances in original animation time.
        tst.b   PanHalf
        beq.s   .done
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
        eori.b  #1,PanHalf
        rts

MoveSprites:
        lea     ChipLeftEven(a5),a0
        lea     ChipLeftOdd(a5),a1
        lea     LeftCursor,a2
        lea     LeftPositions,a3
        bsr.s   MoveSpriteColumn
        lea     ChipRightEven(a5),a0
        lea     ChipRightOdd(a5),a1
        lea     RightCursor,a2
        lea     RightPositions,a3

MoveSpriteColumn:
        ; CPU-side history is the original 8-bit HSTART in colour clocks.
        ; On the first half render the halfway position of each letter;
        ; on the second half commit the original next history state.
        adda.w  #(SpriteRecords-1)*SpriteStride,a0
        adda.w  #(SpriteRecords-1)*SpriteStride,a1
        adda.w  #SpriteRecords-1,a3
        moveq   #SpriteRecords-2,d4
.shift:
        moveq   #0,d0
        move.b  (a3),d0
        moveq   #0,d1
        move.b  -1(a3),d1
        bsr.s   RenderSpritePosition
        suba.w  #SpriteStride,a0
        suba.w  #SpriteStride,a1
        subq.l  #1,a3
        dbf     d4,.shift

        ; The first letter follows the signed historical delta table.
        move.l  (a2),a4
        moveq   #0,d0
        move.b  (a3),d0
        moveq   #0,d1
        move.b  (a4)+,d1
        add.b   d0,d1
        tst.b   MotionHalf
        beq.s   .top
        cmpi.b  #$aa,(a4)
        bne.s   .save
        lea     SpriteMotion,a4
.save:
        move.l  a4,(a2)
.top:
        ; Fall through to render the first letter.
RenderSpritePosition:
        tst.b   MotionHalf
        bne.s   .commit
        add.w   d1,d0                 ; average of doubled old/new X
        bra.s   .write
.commit:
        move.b  d1,(a3)
        move.w  d1,d0
        add.w   d0,d0                 ; exact original next X in pixels
.write:
        ; Hardware HSTART bit 0 lives in SPRxCTL, not SPRxPOS.
        ; Preserve VSTART/VSTOP high bits and the attach bit.
        move.w  d0,d2
        andi.b  #1,d2
        lsr.w   #1,d0
        move.b  d0,1(a0)
        move.b  d0,1(a1)
        andi.b  #$fe,3(a0)
        or.b    d2,3(a0)
        andi.b  #$fe,3(a1)
        or.b    d2,3(a1)
        rts
