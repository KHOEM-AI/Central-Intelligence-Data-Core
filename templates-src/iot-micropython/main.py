# __TITLE__ - blink an LED. Adjust LED_PIN for your board.
from machine import Pin
import time

LED_PIN = 2
led = Pin(LED_PIN, Pin.OUT)

while True:
    led.value(not led.value())
    time.sleep_ms(500)
