// __TITLE__ - blink the built-in LED and print over serial.
const unsigned long INTERVAL_MS = 500;

void setup() {
  pinMode(LED_BUILTIN, OUTPUT);
  Serial.begin(115200);
}

void loop() {
  static bool on = false;
  on = !on;
  digitalWrite(LED_BUILTIN, on ? HIGH : LOW);
  Serial.println(on ? "LED on" : "LED off");
  delay(INTERVAL_MS);
}
