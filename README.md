# Mouver

A lightweight PowerShell script that keeps your Windows session alive by periodically moving the mouse cursor and preventing screen lock / sleep.

## How it works

Mouver combines two techniques to prevent your session from locking:

1. **Random mouse movement** – the cursor is nudged by a small random offset (±15 px) at a configurable interval.
2. **`SetThreadExecutionState`** – the Windows API is called with `ES_CONTINUOUS | ES_SYSTEM_REQUIRED | ES_DISPLAY_REQUIRED` to block the screensaver and system sleep.

Press **Ctrl+C** to stop — the script cleanly resets the execution state on exit.

## Requirements

- Windows with PowerShell 5.1+ (or PowerShell 7+)
- .NET `System.Windows.Forms` assembly (included with Windows)

## Usage

```powershell
# Default interval: 30 seconds
.\Mouver.ps1

# Custom interval (e.g. every 10 seconds)
.\Mouver.ps1 -IntervalSeconds 10
```

### Parameters

| Parameter | Type | Default | Range | Description |
|-----------|------|---------|-------|-------------|
| `IntervalSeconds` | int | 30 | 1 – 3600 | Seconds between each cursor movement |

## Example output

```
Mouver - keeping your session alive
  Interval : 30 s
  Stop     : Ctrl+C

[14:32:01] (960,540) -> (972,533)
```
