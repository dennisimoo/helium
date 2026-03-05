# Helium

A lightweight macOS overlay that captures your screen and answers questions using AI.

![icon](icon.svg)

## Features

- **⌃ Space** — Capture screen, show full answer with markdown + math rendering
- **⌃ ⌥ S** — Quick answer: small fade-in panel, bottom-right, just the direct answer
- Transparent, draggable overlay with frosted glass background
- Streams responses in real-time
- Remembers window position
- Auto-resets after 5 minutes of inactivity

## Install

Download the latest `.dmg` from [Releases](https://github.com/dennisimoo/helium/releases), open it, and drag Helium to Applications.

## Setup

1. Launch Helium — a ✦ icon appears in your menu bar
2. Click ✦ → Settings → enter your [OpenAI API key](https://platform.openai.com/api-keys)
3. Grant Screen Recording permission when prompted (System Settings → Privacy → Screen Recording)
4. Press **⌃ Space** to capture and analyze

## Build from source

```bash
git clone https://github.com/dennisimoo/helium.git
cd helium
./build.sh
open build/Helium.app
```

Requires Xcode command line tools and macOS 13+.

## License

MIT
