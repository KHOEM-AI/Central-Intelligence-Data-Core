(* __TITLE__ - IEC 61131-3 Structured Text: start/stop motor latch *)
PROGRAM Main
VAR
    start_button : BOOL;
    stop_button  : BOOL;
    motor        : BOOL;
END_VAR

motor := (start_button OR motor) AND NOT stop_button;

END_PROGRAM
