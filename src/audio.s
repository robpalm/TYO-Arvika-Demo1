        ; IOAudio and MsgPort offsets, compatible with Exec V33/34.
IO_REPLYPORT   equ     14
IO_MNLENGTH    equ     18
IO_UNIT        equ     24
IOA_KEY        equ     32
IOA_DATA       equ     34
IOA_LENGTH     equ     38
IOA_SIZE       equ     68
MP_FLAGS       equ     14
MP_SIGBIT      equ     15
MP_SIGTASK     equ     16
MP_MSGLIST     equ     20
NT_MSGPORT     equ     4
AUDIO_DMA      equ     3
AUDIO_INT      equ     $0180
AUDIO_ADK      equ     $0033
SAMPLE_WORDS   equ     $8a01
SAMPLE_PERIOD  equ     $0166
SAMPLE_VOLUME  equ     $0040

ReserveAudio:
        ; OpenDevice allocates the requested pair at the lowest precedence.
        ; If they are not free, keep the graphics running without sound.
        move.w  DMACONR,d0
        andi.w  #AUDIO_DMA,d0
        bne.w   .done
        move.l  ABSEXECBASE.w,a6
        moveq   #-1,d0
        jsr     AllocSignal(a6)
        tst.l   d0
        bmi.w   .done
        lea     AudioPort,a0
        move.b  #NT_MSGPORT,8(a0)
        clr.b   MP_FLAGS(a0)
        move.b  d0,MP_SIGBIT(a0)
        lea     MP_MSGLIST(a0),a1
        lea     4(a1),a2
        move.l  a2,(a1)
        clr.l   4(a1)
        move.l  a1,8(a1)
        suba.l  a1,a1
        jsr     FindTask(a6)
        move.l  d0,AudioPort+MP_SIGTASK

        lea     AudioRequest,a1
        move.b  #$80,9(a1)              ; signed -128: don't steal
        lea     AudioPort,a0
        move.l  a0,IO_REPLYPORT(a1)
        move.w  #IOA_SIZE,IO_MNLENGTH(a1)
        clr.w   IOA_KEY(a1)
        lea     AudioChannels(pc),a0
        move.l  a0,IOA_DATA(a1)
        move.l  #1,IOA_LENGTH(a1)
        lea     AudioName(pc),a0
        moveq   #0,d0
        moveq   #0,d1
        jsr     OpenDevice(a6)
        tst.l   d0
        bne.w   ReleaseAudioSignal
        move.b  #1,AudioReserved
.done:
        rts

StartSample:
        tst.b   AudioReserved
        beq.w   .done
        ; Both channels must start together, as in the original. The device
        ; reserves them; the Paula registers below play the one raw loop.
        move.w  INTENAR,d0
        andi.w  #AUDIO_INT,d0
        move.w  d0,SavedAudioINT
        move.w  ADKCONR,d0
        andi.w  #AUDIO_ADK,d0
        move.w  d0,SavedAudioADK
        move.w  #AUDIO_INT,INTENA
        move.w  #AUDIO_INT,INTREQ
        move.w  #AUDIO_ADK,ADKCON
        lea     OriginalSample,a0
        move.l  a0,AUD0
        move.l  a0,AUD1
        move.w  #SAMPLE_WORDS,AUD0+4
        move.w  #SAMPLE_WORDS,AUD1+4
        move.w  #SAMPLE_PERIOD,AUD0+6
        move.w  #SAMPLE_PERIOD,AUD1+6
        move.w  #SAMPLE_VOLUME,AUD0+8
        move.w  #SAMPLE_VOLUME,AUD1+8
        move.w  #$8000+AUDIO_DMA,DMACON
.done:
        rts

StopSample:
        tst.b   AudioReserved
        beq.w   .done
        move.w  #0,AUD0+8
        move.w  #0,AUD1+8
        move.w  #AUDIO_DMA,DMACON
        move.w  #AUDIO_INT,INTREQ
        move.w  #AUDIO_INT,INTREQ
        move.w  SavedAudioADK,d0
        ori.w   #$8000,d0
        move.w  d0,ADKCON
        move.l  ABSEXECBASE.w,a6
        lea     AudioRequest,a1
        jsr     CloseDevice(a6)
        move.w  SavedAudioINT,d0
        ori.w   #$8000,d0
        move.w  d0,INTENA
        clr.b   AudioReserved
        bra.w   ReleaseAudioSignal
.done:
        rts

ReleaseAudioSignal:
        moveq   #0,d0
        move.b  AudioPort+MP_SIGBIT,d0
        jmp     FreeSignal(a6)

AudioChannels: dc.b AUDIO_DMA
AudioName:     dc.b "audio.device",0
        even
