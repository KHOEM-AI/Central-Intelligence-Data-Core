local M = {}
function M.greet(n) return "Hello, " .. n end
if arg and arg[0] and arg[0]:match("main.lua$") then print(M.greet("KHOEM")) end
return M
