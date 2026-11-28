#include <stdio.h>

#include "freertos/FreeRTOS.h"
#include "freertos/task.h"

void app_main(void)
{
    int tick = 0;
    while (1) {
        printf("__NAME__ tick %d\n", tick++);
        vTaskDelay(pdMS_TO_TICKS(1000));
    }
}
