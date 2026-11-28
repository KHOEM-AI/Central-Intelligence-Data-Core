package.path = "./?.lua;" .. package.path
local m = require("main")
assert(m.greet("A") == "Hello, A")
print("ok")
