"use strict";
let clicks = 0;
document.getElementById("btn").addEventListener("click", () => {
  clicks += 1;
  document.getElementById("msg").textContent = `Clicked ${clicks} time(s)`;
});
