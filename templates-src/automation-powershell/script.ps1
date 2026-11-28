# __TITLE__ - PowerShell script template.
[CmdletBinding()]
param(
    [string]$Name = "world"
)

$ErrorActionPreference = "Stop"
Write-Output "Hello, $Name!"
