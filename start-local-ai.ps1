$ErrorActionPreference = "Stop"

$modelExecutable = Get-ChildItem -Path (Join-Path $PSScriptRoot "tools\realesrgan") -Filter "realesrgan-ncnn-vulkan.exe" -Recurse -ErrorAction SilentlyContinue | Select-Object -First 1
$script:ProjectRoot = $PSScriptRoot
$script:ModelExecutable = if ($modelExecutable) { $modelExecutable.FullName } else { $null }
$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add("http://127.0.0.1:8765/")
$listener.Start()

Write-Host "Foto Beauty local AI is listening at http://127.0.0.1:8765/"
Write-Host "Only this computer can connect. Press Ctrl+C to stop."
if (-not $script:ModelExecutable) {
    Write-Host "Real-ESRGAN is not installed yet. Run .\setup-local-ai.ps1 to enable AI enhancement."
}

function Send-Bytes {
    param(
        [System.Net.HttpListenerResponse]$Response,
        [int]$StatusCode,
        [string]$ContentType,
        [byte[]]$Body
    )

    $Response.StatusCode = $StatusCode
    $Response.ContentType = $ContentType
    $Response.ContentLength64 = $Body.Length
    $Response.OutputStream.Write($Body, 0, $Body.Length)
    $Response.Close()
}

function Send-Text {
    param(
        [System.Net.HttpListenerResponse]$Response,
        [int]$StatusCode,
        [string]$Message
    )

    $body = [System.Text.Encoding]::UTF8.GetBytes($Message)
    Send-Bytes -Response $Response -StatusCode $StatusCode -ContentType "text/plain; charset=utf-8" -Body $body
}

while ($listener.IsListening) {
    try {
        $context = $listener.GetContext()
    }
    catch [System.Net.HttpListenerException] {
        break
    }

    $request = $context.Request
    $response = $context.Response
    $path = $request.Url.AbsolutePath

    if ($request.HttpMethod -eq "GET" -and ($path -eq "/" -or $path -eq "/index.html")) {
        $htmlPath = Join-Path $script:ProjectRoot "index.html"
        $html = [System.IO.File]::ReadAllBytes($htmlPath)
        Send-Bytes -Response $response -StatusCode 200 -ContentType "text/html; charset=utf-8" -Body $html
        continue
    }

    if ($request.HttpMethod -eq "GET" -and $path -eq "/api/health") {
        $status = if ($script:ModelExecutable) { "ready" } else { "setup-required" }
        $health = [System.Text.Encoding]::UTF8.GetBytes("{`"status`":`"$status`",`"models`":[`"realistic-glamour`",`"ultrasharp`",`"cartoon`"],`"scope`":`"local-only`"}")
        Send-Bytes -Response $response -StatusCode 200 -ContentType "application/json; charset=utf-8" -Body $health
        continue
    }

    if ($request.HttpMethod -ne "POST" -or $path -ne "/api/enhance") {
        Send-Text -Response $response -StatusCode 404 -Message "Route not found."
        continue
    }
    $modelKey = $request.QueryString["model"]
    if ([string]::IsNullOrWhiteSpace($modelKey)) {
        $modelKey = "ultrasharp"
    }
    switch ($modelKey) {
        "realistic-glamour" { $modelName = "realesrgan-x4plus"; break }
        "ultrasharp" { $modelName = "realesrgan-x4plus"; break }
        "cartoon" { $modelName = "realesrgan-x4plus-anime"; break }
        "openworld" {
            Send-Text -Response $response -StatusCode 501 -Message "Open-world concept generation requires a separate generative model."
            continue
        }
        default {
            Send-Text -Response $response -StatusCode 400 -Message "Choose a supported local upscaling model."
            continue
        }
    }
    if (-not $script:ModelExecutable) {
        Send-Text -Response $response -StatusCode 503 -Message "Real-ESRGAN is not installed. Run .\setup-local-ai.ps1 and restart the local server."
        continue
    }

    $mediaType = ($request.ContentType -split ";", 2)[0].Trim().ToLowerInvariant()
    $extension = switch ($mediaType) {
        "image/jpeg" { ".jpg"; break }
        "image/png" { ".png"; break }
        "image/webp" { ".webp"; break }
        default { $null }
    }
    if (-not $extension) {
        Send-Text -Response $response -StatusCode 415 -Message "Use a JPEG, PNG, or WEBP photo."
        continue
    }

    if ($request.ContentLength64 -le 0) {
        Send-Text -Response $response -StatusCode 400 -Message "The uploaded photo is empty."
        continue
    }
    if ($request.ContentLength64 -gt 20971520) {
        Send-Text -Response $response -StatusCode 413 -Message "Photos must be 20 MB or smaller."
        continue
    }

    $temporaryDirectory = Join-Path $env:TEMP ("foto-beauty-ai-" + [guid]::NewGuid().ToString("N"))
    New-Item -ItemType Directory -Path $temporaryDirectory | Out-Null
    $inputPath = Join-Path $temporaryDirectory ("input" + $extension)
    $outputPath = Join-Path $temporaryDirectory "enhanced.png"
    $memoryStream = New-Object System.IO.MemoryStream
    $request.InputStream.CopyTo($memoryStream)
    $photoBytes = $memoryStream.ToArray()
    $memoryStream.Dispose()

    if ($photoBytes.Length -gt 20971520) {
        Remove-Item -LiteralPath $temporaryDirectory -Recurse -Force
        Send-Text -Response $response -StatusCode 413 -Message "Photos must be 20 MB or smaller."
        continue
    }
    [System.IO.File]::WriteAllBytes($inputPath, $photoBytes)

    $previousErrorActionPreference = $ErrorActionPreference
    try {
        $ErrorActionPreference = "Continue"
        $modelOutput = & $script:ModelExecutable -i $inputPath -o $outputPath -n $modelName -s 4 -f "png" 2>&1
        $modelExitCode = $LASTEXITCODE
    }
    finally {
        $ErrorActionPreference = $previousErrorActionPreference
    }
    if ($modelExitCode -ne 0 -or -not (Test-Path -LiteralPath $outputPath)) {
        Write-Host "Real-ESRGAN model $modelName failed (exit $modelExitCode): $($modelOutput -join ' ')"
        Remove-Item -LiteralPath $temporaryDirectory -Recurse -Force
        Send-Text -Response $response -StatusCode 500 -Message "Enhancement failed. Check the local server window for the model error."
        continue
    }

    $response.StatusCode = 200
    $response.ContentType = "image/png"
    $response.ContentLength64 = (Get-Item -LiteralPath $outputPath).Length
    $outputStream = [System.IO.File]::OpenRead($outputPath)
    $outputStream.CopyTo($response.OutputStream)
    $outputStream.Dispose()
    $response.Close()
    Remove-Item -LiteralPath $temporaryDirectory -Recurse -Force
}

$listener.Stop()
$listener.Close()
