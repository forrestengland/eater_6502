// use a timer interrupt to generate the running clock
#define USE_TIMER_1 true
#include <TimerInterrupt.h>
#include <TimerInterrupt.hpp>
#include <ISR_Timer.h>
#include <ISR_Timer.hpp>

#define clockPin 2 // clock output pin
#define button1Pin 3 // button pin to change modes
#define button2Pin 4 // single step button
#define clockSpeedPin A0 // clock speed pot
const int addressBus[16] = {22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37};
const int dataBus[8] = {38,39,40,41,42,43,44,45};
#define rwPin 46

// modes
enum {
  clockMode_singleStep,
  clockMode_running
};

int clockMode = clockMode_running; // current clock mode
int oldButton1State = 1; // last button 1 state
int oldButton2State = 1; // last button 2 state
int clockSpeed = 10; // ms between clock rising edges
int clockState = 0; // clock pin state

void setClock(int state) {
  digitalWrite(clockPin, state);
  if (state == 1) {
    int address = 0;
    for (int i=0; i<16; i++) {
      int pinState = digitalRead(addressBus[i]);
      //    if (pinState) Serial.println("1");
      address |= pinState << i;
      //    Serial.print(pinState);
    }
    int data = 0;
    for (int i=0; i<8; i++) {
      int pinState = digitalRead(dataBus[i]);
      data |= pinState << i;
    }
    int pinState = digitalRead(rwPin);
    char msg[255];
    sprintf(msg, "0x%04x:0x%02x:%c", address, data, pinState == 1 ? 'r' : 'w');
    Serial.println(msg);
  }
}

// this is called when our timer time is up
void timerInterrupt() {

  //  Serial.println("timerInterrupt\n");
  
  clockState = !clockState;
  
  if (clockState) {
    
    setClock(1);
        
  } else {
    
    setClock(0);
    
  }
}

void setup() {

  Serial.begin(57600);
  Serial.println("starting");

  pinMode(clockPin, OUTPUT);
  pinMode(button1Pin, INPUT_PULLUP);
  pinMode(button2Pin, INPUT_PULLUP);

  for (int i=0; i<16; i++) {
    pinMode(addressBus[i], INPUT);
  }

  for (int i=0; i<8; i++) {
    pinMode(dataBus[i], INPUT);
  }

  pinMode(rwPin, INPUT);

  ITimer1.init();
  ITimer1.attachInterruptInterval(clockSpeed / 2, timerInterrupt);

  Serial.println("setup complete");
}

void loop() {

  int button1State = digitalRead(button1Pin);
  
  if (button1State != oldButton1State) {

    //    Serial.print("button 1 changed:");
    //    Serial.println(button1State);

    if (!button1State) { // button was just pressed
    
      clockMode = !clockMode; // switch clock modes 
    
      if (clockMode == clockMode_singleStep) { 
      
	Serial.println("single step clock mode\n"); 
        ITimer1.detachInterrupt();
      
      } else { 
      
	Serial.println("running clock mode\n"); 
        ITimer1.attachInterruptInterval(clockSpeed / 2, timerInterrupt);        
      }
      
    }

    oldButton1State = button1State;
  } 

  int button2State = digitalRead(button2Pin);
  if (button2State != oldButton2State) {
    if (!button2State) {
      if (clockMode == clockMode_singleStep) {
	//	Serial.println("button 2 pressed, single stepping clock to 1\n");
	setClock(1);
      }
    } else {
      if (clockMode == clockMode_singleStep) {
	//	Serial.println("button 2 pressed, single stepping clock to 0\n");
	digitalWrite(clockPin, 0);
	setClock(0);
      }      
    }
    oldButton2State = button2State;
  }

  /* int newClockSpeed = analogRead(A0); */
  /* if (newClockSpeed != clockSpeed) { */
  /*   clockSpeed = newClockSpeed; */
  /*   Serial.print("clock speed changed to "); */
  /*   Serial.println(clockSpeed); */
  /*   ITimer1.detachInterrupt(); */
  /*   ITimer1.attachInterruptInterval(clockSpeed / 2, timerInterrupt); */
  /* } */

}
