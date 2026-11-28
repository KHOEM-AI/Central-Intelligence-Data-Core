import { Controller, Get, Query } from "@nestjs/common";

@Controller()
export class AppController {
  @Get("health")
  health(): { status: string } {
    return { status: "ok" };
  }

  @Get("api/hello")
  hello(@Query("name") name = "world"): { message: string } {
    return { message: `Hello, ${name}!` };
  }
}
