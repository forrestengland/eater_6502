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
  sta PORTB
  lda #0 ; clear rw/rw/e bits
  sta PORTA
  lda #E ; set enable bit to send the instruction
  sta PORTA
  lda #0 ; clear rw/rw/e bits
  sta PORTA


;  jsr lcd_instruction

  lda #%00001110 ; display on, cursor on, blink off
  sta PORTB
  lda #0 ; clear rw/rw/e bits
  sta PORTA
  lda #E ; set enable bit to send the instruction
  sta PORTA
  lda #0 ; clear rw/rw/e bits
  sta PORTA

;  jsr lcd_instruction

  lda #%00000110 ; increment and shift cursor, don't scroll
  sta PORTB
  lda #0 ; clear rw/rw/e bits
  sta PORTA
  lda #E ; set enable bit to send the instruction
  sta PORTA
  lda #0 ; clear rw/rw/e bits
  sta PORTA

;  jsr lcd_instruction

  lda #"H"
  sta PORTB
  lda #RS ; set rs to send data
  sta PORTA
  lda #(RS|E) ; set enable bit and rs to send the instruction
  sta PORTA
  lda #RS ; set the register select bit
  sta PORTA
;  jsr print_char

  lda #"e"
  sta PORTB
  lda #RS ; set rs to send data
  sta PORTA
  lda #(RS|E) ; set enable bit and rs to send the instruction
  sta PORTA
  lda #RS ; set the register select bit
  sta PORTA
;  jsr print_char

  lda #"l"
  sta PORTB
  lda #RS ; set rs to send data
  sta PORTA
  lda #(RS|E) ; set enable bit and rs to send the instruction
  sta PORTA
  lda #RS ; set the register select bit
  sta PORTA
;  jsr print_char

  lda #"l"
  sta PORTB
  lda #RS ; set rs to send data
  sta PORTA
  lda #(RS|E) ; set enable bit and rs to send the instruction
  sta PORTA
  lda #RS ; set the register select bit
  sta PORTA
;  jsr print_char

  lda #"o"
  sta PORTB
  lda #RS ; set rs to send data
  sta PORTA
  lda #(RS|E) ; set enable bit and rs to send the instruction
  sta PORTA
  lda #RS ; set the register select bit
  sta PORTA
;  jsr print_char

  lda #","
  sta PORTB
  lda #RS ; set rs to send data
  sta PORTA
  lda #(RS|E) ; set enable bit and rs to send the instruction
  sta PORTA
  lda #RS ; set the register select bit
  sta PORTA
;  jsr print_char

  lda #" "
  sta PORTB
  lda #RS ; set rs to send data
  sta PORTA
  lda #(RS|E) ; set enable bit and rs to send the instruction
  sta PORTA
  lda #RS ; set the register select bit
  sta PORTA
;  jsr print_char

  lda #"W"
  sta PORTB
  lda #RS ; set rs to send data
  sta PORTA
  lda #(RS|E) ; set enable bit and rs to send the instruction
  sta PORTA
  lda #RS ; set the register select bit
  sta PORTA
;  jsr print_char

  lda #"o"
  sta PORTB
  lda #RS ; set rs to send data
  sta PORTA
  lda #(RS|E) ; set enable bit and rs to send the instruction
  sta PORTA
  lda #RS ; set the register select bit
  sta PORTA
;  jsr print_char

  lda #"r"
  sta PORTB
  lda #RS ; set rs to send data
  sta PORTA
  lda #(RS|E) ; set enable bit and rs to send the instruction
  sta PORTA
  lda #RS ; set the register select bit
  sta PORTA
;  jsr print_char

  lda #"l"
  sta PORTB
  lda #RS ; set rs to send data
  sta PORTA
  lda #(RS|E) ; set enable bit and rs to send the instruction
  sta PORTA
  lda #RS ; set the register select bit
  sta PORTA
;  jsr print_char

  lda #"d"
  sta PORTB
  lda #RS ; set rs to send data
  sta PORTA
  lda #(RS|E) ; set enable bit and rs to send the instruction
  sta PORTA
  lda #RS ; set the register select bit
  sta PORTA
;  jsr print_char

  lda #"!"
  sta PORTB
  lda #RS ; set rs to send data
  sta PORTA
  lda #(RS|E) ; set enable bit and rs to send the instruction
  sta PORTA
  lda #RS ; set the register select bit
  sta PORTA
;  jsr print_char

loop: 
	jmp loop

lcd_wait:
	lda #RW
	sta PORTA

lcd_instruction:  
  sta PORTB
  lda #0 ; clear rw/rw/e bits
  sta PORTA
  lda #E ; set enable bit to send the instruction
  sta PORTA
  lda #0 ; clear rw/rw/e bits
  sta PORTA
  rts

print_char: 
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

