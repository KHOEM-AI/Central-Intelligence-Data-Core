from pathlib import Path

SCRIPT = Path(__file__).resolve().parents[1] / "script.ps1"

def test_script_declares_name_parameter_and_safe_error_mode():
    text = SCRIPT.read_text()
    assert "[CmdletBinding()]" in text
    assert '[string]$Name = "world"' in text
    assert '$ErrorActionPreference = "Stop"' in text

def test_script_outputs_greeting_using_parameter():
    text = SCRIPT.read_text()
    assert 'Write-Output "Hello, $Name!"' in text
