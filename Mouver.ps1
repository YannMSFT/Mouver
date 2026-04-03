<#
.SYNOPSIS
    Moves the mouse cursor at regular intervals to prevent screen lock and sleep.

.DESCRIPTION
    Mouver keeps your session alive by periodically moving the mouse cursor
    randomly and calling SetThreadExecutionState to prevent both the screensaver
    and system sleep. Press Ctrl+C to stop.

.PARAMETER IntervalSeconds
    Seconds between each cursor movement (1-3600). Default: 60.

.EXAMPLE
    .\Mouver.ps1
    Moves the cursor every 60 seconds.

.EXAMPLE
    .\Mouver.ps1 -IntervalSeconds 10
    Moves the cursor every 10 seconds.
#>
[CmdletBinding()]
param(
    [Parameter(Position = 0)]
    [ValidateRange(1, 3600)]
    [int]$IntervalSeconds = 30
)

Set-StrictMode -Version Latest

Add-Type -AssemblyName System.Windows.Forms

$esSignature = @'
[DllImport("kernel32.dll")]
public static extern int SetThreadExecutionState(int esFlags);
'@
$ES = Add-Type -MemberDefinition $esSignature -Name "ES_$([guid]::NewGuid().ToString('N'))" -Namespace Mouver -PassThru

# ES_CONTINUOUS | ES_SYSTEM_REQUIRED | ES_DISPLAY_REQUIRED (signed int representation)
$keepFlags = -2147483645  # 0x80000003 as signed int32
$rng = [System.Random]::new()

Write-Host 'Mouver - keeping your session alive' -ForegroundColor Cyan
Write-Host "  Interval : $IntervalSeconds s" -ForegroundColor DarkCyan
Write-Host '  Stop     : Ctrl+C' -ForegroundColor Yellow
Write-Host ''

try {
    while ($true) {
        $ES::SetThreadExecutionState($keepFlags) | Out-Null

        $pos = [System.Windows.Forms.Cursor]::Position
        $dx = $rng.Next(-15, 16)
        $dy = $rng.Next(-15, 16)
        [System.Windows.Forms.Cursor]::Position = [System.Drawing.Point]::new($pos.X + $dx, $pos.Y + $dy)

        Write-Host ("`r[{0}] ({1},{2}) -> ({3},{4})  " -f (Get-Date -Format 'HH:mm:ss'), $pos.X, $pos.Y, ($pos.X + $dx), ($pos.Y + $dy)) -NoNewline

        Start-Sleep -Seconds $IntervalSeconds
    }
}
finally {
    $ES::SetThreadExecutionState(-2147483648) | Out-Null  # ES_CONTINUOUS only
    Write-Host ''
    Write-Host 'Mouver stopped.' -ForegroundColor Cyan
}
