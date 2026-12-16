; Original top-level Copper commands, with placeholder DMA addresses.
CopperTemplate:
        dc.w    $0100,$3200
CopperFine:
        dc.w    $0102,$0000
        dc.w    $0104,$00ff
        dc.w    $0108,$0022
        dc.w    $010a,$0022
        dc.w    $008e,$1a61
        dc.w    $0090,$2ce1
        dc.w    $0092,$0028
        dc.w    $0094,$00e0
CopperPlanes:
        dc.w    $00e0,$0000
        dc.w    $00e2,$0000
        dc.w    $00e4,$0000
        dc.w    $00e6,$0000
        dc.w    $00e8,$0000
        dc.w    $00ea,$0000
        dc.w    $0180,$0000
        dc.w    $0182,$0eca
        dc.w    $0184,$0c1f
        dc.w    $0186,$0507
        dc.w    $0188,$0f0a
        dc.w    $018a,$0f80
        dc.w    $018c,$0b52
        dc.w    $018e,$0fc7
CopperSprites:
        dc.w    $0120,$0000
        dc.w    $0122,$0000
        dc.w    $0124,$0000
        dc.w    $0126,$0000
        dc.w    $0128,$0000
        dc.w    $012a,$0000
        dc.w    $012c,$0000
        dc.w    $012e,$0000
        dc.w    $0180,$0000
        dc.w    $01a2,$0000
        dc.w    $01a4,$0fd8
        dc.w    $01a6,$0da6
        dc.w    $01a8,$0b74
        dc.w    $01aa,$0953
        dc.w    $01ac,$0732
        dc.w    $01ae,$0511
        dc.w    $01b0,$0000
        dc.w    $01b2,$0900
        dc.w    $01b4,$0000
        dc.w    $01b6,$0f00
        dc.w    $01b8,$0c00
        dc.w    $01ba,$0700
        dc.w    $01bc,$0fbe
        dc.w    $01be,$0fff
        dc.w    $1001,$fffe
CopperChain:
        dc.w    $0084,$0000
        dc.w    $0086,$0000
        dc.w    $008a,$0000
        dc.w    $ffff,$fffe
CopperTemplateEnd:
        ifgt CopperTemplateEnd-CopperTemplate-ChipCopper2
        fail "Copper lists overlap"
        endc
EvenSprites:
        incbin "assets/display/sprite-pair-even.bin"
EvenSpritesEnd:
        ifne EvenSpritesEnd-EvenSprites-SpriteBytes
        fail "Invalid even sprite stream size"
        endc
OddSprites:
        incbin "assets/display/sprite-pair-odd.bin"
OddSpritesEnd:
        ifne OddSpritesEnd-OddSprites-SpriteBytes
        fail "Invalid odd sprite stream size"
        endc
RampColors:
        incbin "assets/display/copper-ramp-rgb12.bin"
RampColorsEnd:
        ifne RampColorsEnd-RampColors-RampLines*6
        fail "Invalid Copper ramp size"
        endc
        even
