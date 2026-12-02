# Restarting Foto Beauty AI on Windows

This guide restarts the local Real-ESRGAN service and loads the latest model routes, including **Realistic Glamour**. The service runs only on this computer at `127.0.0.1:8765`.

## 1. Stop the old service

If a PowerShell window is already showing:

```text
Foto Beauty local AI is listening at http://127.0.0.1:8765/
```

click that window and press **Ctrl+C** once. Wait for the prompt to return. Leave other PowerShell windows alone.

If you are unsure whether a service is running, open a new PowerShell window and check:

```powershell
Get-NetTCPConnection -LocalPort 8765 -State Listen -ErrorAction SilentlyContinue |
  Select-Object LocalAddress, LocalPort, OwningProcess
```

No output means nothing is listening on that port. If you see a listener but cannot find the PowerShell window that started Foto Beauty, do not stop an unknown process or PID 4 (`System`). Ask for help identifying it before terminating anything.

## 2. Open the project folder

Open PowerShell in VS Code with **Terminal → New Terminal** or press **Ctrl+`**. Run:

```powershell
Set-Location -LiteralPath "D:\foto beauty ai\Foto Beauty"
Test-Path .\start-local-ai.ps1
```

The second command should print `True`. If it prints `False`, the terminal is in the wrong folder; open the Foto Beauty project folder and repeat.

## 3. Start the updated service

Run:

```powershell
.\start-local-ai.ps1
```

If PowerShell says script execution is blocked, run this instead from the project folder:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File ".\start-local-ai.ps1"
```

Keep this PowerShell window open while using the AI. A successful start prints:

```text
Foto Beauty local AI is listening at http://127.0.0.1:8765/
Only this computer can connect. Press Ctrl+C to stop.
```

If the start command reports that the address conflicts with an existing registration, return to step 1 and stop the existing Foto Beauty instance first. Do not kill unrelated processes.

## 4. Confirm the new service is ready

Open a second PowerShell terminal in the project folder and run:

```powershell
Invoke-RestMethod -Uri "http://127.0.0.1:8765/api/health" |
  ConvertTo-Json -Depth 3
```

The response should include:

```json
{
  "status": "ready",
  "models": [
    "realistic-glamour",
    "ultrasharp",
    "cartoon"
  ],
  "scope": "local-only"
}
```

If `status` is `setup-required`, install the model package once:

```powershell
.\setup-local-ai.ps1
```

Then stop the service with **Ctrl+C** and start it again. The health endpoint should then report `ready`.

## 5. Open and use the studio

In Chrome or Edge, open:

<http://127.0.0.1:8765/>

If the page was already open, refresh it with **Ctrl+F5**. Do not open `index.html` directly with a `file://` address; the local AI API is available through the `http://127.0.0.1:8765/` page.

1. Upload a JPEG, PNG, or WEBP image up to 20 MB.
2. Select **Realistic Glamour**, **UltraSharp**, or **Art & CG**.
3. Click **Enhance with …** and wait for the local processing to finish.
4. Drag the **Before / after** slider to compare the original and enhanced images.
5. Use **Export 4K PNG** to save the processed result.

Realistic Glamour is a preset using the installed Real-ESRGAN x4plus photo model, not separate model weights. Art & CG upscales existing anime/cartoon artwork. Face restoration and prompt-based generation are not installed; the prompt helper does not send its text to the upscaler.

## Troubleshooting

### Browser says `ERR_CONNECTION_REFUSED`

The service is not running, or its PowerShell window was closed. Repeat steps 2 and 3, keep the server window open, then refresh the page.

### Port 8765 is already in use

Find the Foto Beauty PowerShell window and press **Ctrl+C** there before starting another copy. If you cannot identify the window, do not terminate a process by guesswork; ask for help identifying the listener.

### Health reports `setup-required`

Run `.\setup-local-ai.ps1`, wait for it to finish, stop the server with **Ctrl+C**, then start it again.

### Enhancement fails or the server window prints a model error

Check that the photo is JPEG, PNG, or WEBP and no larger than 20 MB. Read the error in the server PowerShell window. The Windows model uses Vulkan, so update the graphics driver if the error indicates Vulkan or GPU initialization failed.

### Realistic Glamour is missing from the health response

The browser is reaching an older service process. Stop the Foto Beauty server with **Ctrl+C**, start it again using step 3, then repeat the health check and refresh the browser with **Ctrl+F5**.

## Stop the service

When finished, focus the PowerShell window running Foto Beauty and press **Ctrl+C**. The service is loopback-only; friends on other devices cannot connect to it.
