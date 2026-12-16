; Signed movement deltas from the original; $AA ends a sequence.
PanSchedule:
        dc.l    PanCurveA,PanCurveF
        dc.l    PanCurveD,PanCurveF
        dc.l    PanCurveB,PanCurveC
        dc.l    PanCurveE,PanCurveF
        dc.l    PanCurveB,PanCurveF
        dc.l    PanCurveD,PanCurveC
        dc.l    PanCurveE,PanCurveC
        dc.l    PanCurveA,PanCurveF
PanCurveA:
        dc.b $00,$02,$02,$03,$04,$05,$06,$07,$07,$08,$08,$09,$09,$0a,$0a,$0b
        dc.b $0b,$0b,$0b,$0b,$0b,$0b,$0a,$0a,$09,$09,$08,$08,$07,$07,$06,$05
        dc.b $04,$03,$02,$02,$00,$fe,$fe,$fd,$fc,$fb,$fa,$f9,$f9,$f8,$f8,$f7
        dc.b $f7,$f6,$f6,$f5,$f5,$f5,$f5,$f5,$f5,$f5,$f6,$f6,$f7,$f7,$f8,$f8
        dc.b $f9,$f9,$fa,$fb,$fc,$fd,$fe,$fe,$aa
PanCurveB:
        dc.b $00,$01,$01,$02,$03,$04,$05,$06,$07,$07,$08,$08,$09,$09,$0a,$0a
        dc.b $0b,$0b,$0b,$0b,$0b,$0b,$0b,$0a,$0a,$09,$09,$08,$08,$07,$07,$06
        dc.b $05,$04,$03,$02,$01,$01,$00,$ff,$ff,$fe,$fd,$fc,$fb,$fa,$f9,$f9
        dc.b $f8,$f8,$f7,$f7,$f6,$f6,$f5,$f5,$f5,$f5,$f5,$f5,$f5,$f6,$f6,$f7
        dc.b $f7,$f8,$f8,$f9,$f9,$fa,$fb,$fc,$fd,$fe,$ff,$ff,$aa
PanCurveC:
        dc.b $00,$01,$02,$04,$05,$06,$07,$08,$09,$0a,$0b,$0b,$0c,$0d,$0d,$0e
        dc.b $0e,$0e,$0e
PanInitialX:
        dc.b $0e,$0e,$0e,$0d,$0d,$0c,$0b,$0b,$0a,$09,$08,$07,$06,$05,$04,$02
        dc.b $01,$00,$ff,$fe,$fc,$fb,$fa,$f9,$f8,$f7,$f6,$f5,$f5,$f4,$f3,$f3
        dc.b $f2,$f2,$f2,$f2,$f2,$f2,$f2,$f3,$f3,$f4,$f5,$f5,$f6,$f7,$f8,$f9
        dc.b $fa,$fb,$fc,$fe,$ff,$aa
PanCurveD:
        dc.b $01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$02,$02,$02,$02,$02
        dc.b $02,$02,$02,$02,$02,$03,$03,$03,$03,$03,$03,$03,$03,$03,$04,$04
        dc.b $04,$04,$04,$04,$04,$04,$05,$05,$05,$05,$05,$05,$05,$06,$06,$06
        dc.b $06,$06,$06,$07,$07,$07,$07,$07,$08,$08,$08,$08,$09,$09,$09,$0a
        dc.b $f6,$f7,$f7,$f7,$f8,$f8,$f8,$f8,$f9,$f9,$f9,$f9,$f9,$fa,$fa,$fa
        dc.b $fa,$fa,$fa,$fb,$fb,$fb,$fb,$fb,$fb,$fb,$fc,$fc,$fc,$fc,$fc,$fc
        dc.b $fc,$fc,$fd,$fd,$fd,$fd,$fd,$fd,$fd,$fd,$fd,$fe,$fe,$fe,$fe,$fe
        dc.b $fe,$fe,$fe,$fe,$fe,$ff,$ff,$00,$00,$00,$00,$00,$aa
PanCurveE:
        dc.b $0a,$09,$09,$09,$08,$08,$08,$08,$07,$07,$07,$07,$07,$06,$06,$06
        dc.b $06,$06,$06,$05,$05,$05,$05,$05,$05,$05,$04,$04,$04,$04,$04,$04
        dc.b $04,$04,$03,$03,$03,$03,$03,$03,$03,$03,$03,$02,$02,$02,$02,$02
        dc.b $02,$02,$02,$02,$02,$01,$01,$00,$00,$00,$00,$00,$ff,$ff,$ff,$ff
        dc.b $ff,$ff,$ff,$ff,$ff,$ff,$ff,$fe,$fe,$fe,$fe,$fe,$fe,$fe,$fe,$fe
        dc.b $fe,$fd,$fd,$fd,$fd,$fd,$fd,$fd,$fd,$fd,$fc,$fc,$fc,$fc,$fc,$fc
        dc.b $fc,$fc,$fb,$fb,$fb,$fb,$fb,$fb,$fb,$fa,$fa,$fa,$fa,$fa,$fa,$f9
        dc.b $f9,$f9,$f9,$f9,$f8,$f8,$f8,$f8,$f7,$f7,$f7,$f6,$aa
PanCurveF:
        dc.b $04,$04,$04,$04,$04,$04,$04,$04,$04,$04,$04,$04,$04,$04,$04,$04
        dc.b $04,$04,$04,$04,$04,$04,$04,$04,$04,$04,$04,$04,$04,$04,$04,$04
        dc.b $04,$04,$04,$04,$04,$04,$04,$04,$04,$04,$04,$04,$04,$04,$04,$04
        dc.b $04,$04,$04,$04,$04,$04,$04,$04,$04,$04,$04,$04,$04,$04,$04,$04
        dc.b $04,$04,$04,$04,$04,$04,$04,$04,$04,$04,$04,$04,$04,$04,$04,$04
        dc.b $fc,$fc,$fc,$fc,$fc,$fc,$fc,$fc,$fc,$fc,$fc,$fc,$fc,$fc,$fc,$fc
        dc.b $fc,$fc,$fc,$fc,$fc,$fc,$fc,$fc,$fc,$fc,$fc,$fc,$fc,$fc,$fc,$fc
        dc.b $fc,$fc,$fc,$fc,$fc,$fc,$fc,$fc,$fc,$fc,$fc,$fc,$fc,$fc,$fc,$fc
        dc.b $fc,$fc,$fc,$fc,$fc,$fc,$fc,$fc,$fc,$fc,$fc,$fc,$fc,$fc,$fc,$fc
        dc.b $fc,$fc,$fc,$fc,$fc,$fc,$fc,$fc,$fc,$fc,$fc,$fc,$fc,$fc,$fc,$fc
        dc.b $aa
SpriteMotion:
        dc.b $00,$01,$01,$02,$02,$03,$03,$03,$04,$04,$05,$05,$05,$05,$06,$06
        dc.b $06,$06,$06,$06,$06,$06,$06,$05,$05,$05,$05,$04,$04,$03,$03,$03
        dc.b $02,$02,$01,$01
SpriteMotionRightStart:
        dc.b $00,$ff,$ff,$fe,$fe,$fd,$fd,$fd,$fc,$fc,$fb,$fb,$fb,$fb,$fa,$fa
        dc.b $fa,$fa,$fa,$fa,$fa,$fa,$fa,$fb,$fb,$fb,$fb,$fc,$fc,$fd,$fd,$fd
        dc.b $fe,$fe,$ff,$ff,$aa
        even
