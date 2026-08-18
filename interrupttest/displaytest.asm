PORTB = $6000
PORTA = $6001
DDRB = $6002
DDRA = $6003
IFR = $600d
IER = $600e
PCR = $600c

value = $0200 ; 2 bytes
mod10 = $0202 ; 2 bytes
message = $0204 ; 6 bytes
counter = $020a ; 2 bytes

E = %10000000
RW = %01000000
RS = %00100000

  .org $8000

reset:  
  ldx #$ff
  txs
  cli

  ; enable interrupt on ca1 pin on io controller
  lda #$82
  sta IER
  ; use falling edge of ca1
  lda #$00
  sta PCR

  lda #%11111111 ; set all pins on port b to output
  sta DDRB

  lda #%11100000 ; set top 3 bits of port b to output
  sta DDRA

  lda #%00111000 ; set 8 bit mode 2 line display 5x8 font
  jsr lcd_instruction

  lda #%00001110 ; display on, cursor on, blink off
  jsr lcd_instruction

  lda #%00000110 ; increment and shift cursor, don't scroll
  jsr lcd_instruction

  lda #%00000001 ; clear lcd command
  jsr lcd_instruction

  lda #0
  sta counter
  sta counter+1

loop:	
  lda #%00000010 ; home
  jsr lcd_instruction

  lda #0
  sta message

  ; convert binary number to decimal
  ; initialize value to be number to convert
  lda counter
  sta value		
  lda counter+1
  sta value+1

divide:	
  ; initialize remainder to 0
  lda #0
  sta mod10
  sta mod10+1
  clc

  ldx #16
divloop:	

  ; rotate quotient and remainder
  rol value
  rol value+1
  rol mod10
  rol mod10+1

  ; a,y = dividend - divisor
  sec ; set carry
  lda mod10
  sbc #10
  tay ; save low byte in Y
  lda mod10+1
  sbc #0
  bcc ignore_result ; branch if carry clear - dividend less than divisor
  sty mod10
  sta mod10+1

ignore_result:	
  dex
  bne divloop ; branch if zero flag is not set  
  rol value ; 
  rol value+1

  lda mod10
  clc
  adc #"0"
;  jsr print_char
  jsr push_char

  ; if value != 0 keep dividing
  lda value
  ora value+1
  bne divide ; branch if value isn't 0

  ldx #0
print:	
  lda message,x
  beq loop
  jsr print_char
  inx
  jmp print

  jmp loop

number:	.word 1729

; message:   .asciiz "Hello, World!"

push_char:	
  pha ; push new first char to stack
  ldy #0

char_loop:	
  lda message,y
  tax
  pla
  sta message,y
  iny
  txa
  pha ; if a is zero we're at end of string
  bne char_loop

  pla
  sta message,y ; add zero to end
  rts

lcd_wait: 
  pha

  lda #%00000000 ; set port b all input
  sta DDRB

lcd_busy: 
  lda #RW
  sta PORTA

  lda #(RW|E) ; set enable bit so we can read
  sta PORTA

  lda PORTB ; read busy flag from lcd

  and #%10000000 ; check busy flag
  bne lcd_busy

  lda #RW
  sta PORTA

  lda #%11111111 ; set port b all input
  sta DDRB
  pla
  rts

lcd_instruction:  
  jsr lcd_wait
  sta PORTB
  lda #0 ; clear rw/rw/e bits
  sta PORTA
  lda #E ; set enable bit to send the instruction
  sta PORTA
  lda #0 ; clear rw/rw/e bits
  sta PORTA
  rts

print_char: 
  jsr lcd_wait
  sta PORTB
  lda #RS ; set rs to send data
  sta PORTA
  lda #(RS|E) ; set enable bit and rs to send the instruction
  sta PORTA
  lda #RS ; set the register select bit
  sta PORTA
  rts

nmi:	
irq:
  ; save registers
  pha
  txa
  pha
  txa
  pha

  inc counter
  bne exit_irq
  inc counter+1
exit_irq:

  ; debounce delay
  ldy #$ff
  ldx #$ff
delay:	
  dex
  bne delay
  dey
  bne delay

  bit PORTA ; clear interrupt

  pla
  tay
  pla
  tax
  pla

  rti

  .org $fffa
  .word nmi
  .word reset
  .word irq

