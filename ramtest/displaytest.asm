PORTB = $6000
PORTA = $6001
DDRB = $6002
DDRA = $6003

E = %10000000
RW = %01000000
RS = %00100000

  .org $8000

reset:  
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

;  lda #%00000010 ; return home lcd command
;  jsr lcd_instruction

  ldx #0
print:  
  lda message,x
  beq loop ; jump if we loaded a 0 (end of string)
  jsr print_char
  inx
  jmp print
  
loop: 
  jmp loop

message:   .asciiz "Hello, World!"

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

  .org $fffc
  .word reset
  .word $0000

