# MonoFilter

![Proudly Made with AI - Gemini Neon](https://img.shields.io/badge/Proudly%20Made%20with%20AI-Gemini%20Neon-8E75B2?style=flat-square)

System-wide monochrome (grayscale) filter tweak for legacy iOS 5 and iOS 6 devices (`armv7`), with a native Settings toggle and intensity slider.

## Features
- System-wide grayscale via QuartzCore `CAFilter` (`colorSaturate`)
- Live-updating Settings toggle and intensity slider (no respring required)
- Optimized for legacy A4/A5 hardware (skips status bar, keyboard, and full-screen OpenGL windows; releases offscreen buffers when windows hide; O(1) associated-object filter caching)

## Requirements
- Jailbroken iOS 5 or iOS 6 device
- MobileSubstrate
- PreferenceLoader

## Building
Requires [Theos](https://theos.dev/) and an iOS 5.1 SDK:

```bash
make clean package FINALPACKAGE=1
```

The release `.deb` (`com.epic994.monofilter`) will be generated in `packages/`.

## Credits
Proudly made with AI using **Gemini Neon**.
