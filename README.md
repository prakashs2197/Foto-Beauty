# Foto Beauty AI — local photo enhancement

To use AI upscaling on this Windows PC, the local service runs the official Real-ESRGAN NCNN Vulkan executable. It listens only on `127.0.0.1`; uploaded photos are processed locally and temporary files are removed after each request.

## Set up the local model

1. Open PowerShell in this project folder.
2. Run `powershell -ExecutionPolicy Bypass -File .\setup-local-ai.ps1`. This downloads the Windows release from the official [Real-ESRGAN project](https://github.com/xinntao/Real-ESRGAN).
3. Start the service with `powershell -ExecutionPolicy Bypass -File .\start-local-ai.ps1`.
4. Open [http://127.0.0.1:8765/](http://127.0.0.1:8765/) in Chrome or Edge. Keep the PowerShell window open while using the AI.
5. Upload a JPEG, PNG, or WEBP photo. **Realistic Glamour** and **UltraSharp** use the installed Real-ESRGAN x4plus photo model; Realistic Glamour is a preset, not separate model weights. **Art & CG** uses the anime upscaler for existing artwork and does not cartoonize regular photos. **Export 4K PNG** saves the enhanced result with a maximum edge of 3840 pixels.

The before/after slider compares the original with the processed result. Color and lighting controls are browser-side adjustments. The prompt helper combines the description, image-condition tags, and optional style details locally; the current upscalers do not read prompts. Face restoration is unavailable because a dedicated face-restoration model is not installed. The **Open-world game concept** option also needs a separate generative model. The app uses a generic open-world concept label rather than a specific game's style.

The service accepts photos up to 20 MB. Video enhancement is not connected. AI upscaling may invent or alter fine details, so review results before sharing. The setup downloads and runs a third-party executable; review its source and license before using it.

The Windows NCNN build needs a compatible Vulkan graphics driver. If the model fails to start, check the error in the PowerShell window; a CPU-oriented backend may be needed for unsupported hardware.

To stop the local service, focus its PowerShell window and press `Ctrl+C`.

For a complete Windows restart walkthrough, health check, and troubleshooting steps, see [Restarting Foto Beauty AI](./RESTART_LOCAL_AI.md).

To share the source with friends through GitHub, follow [Share Foto Beauty AI on GitHub](./SHARE_ON_GITHUB.md). Each friend must install and run the local AI service on their own computer.
