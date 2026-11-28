"use strict";
const { contextBridge } = require("electron");

contextBridge.exposeInMainWorld("appInfo", {
  versions: { electron: process.versions.electron, node: process.versions.node },
});
