"""__TITLE__ - blink an LED on GPIO 17 (BCM numbering)."""
from signal import pause

from gpiozero import LED

led = LED(17)
led.blink(on_time=0.5, off_time=0.5)
pause()
