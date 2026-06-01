# SSD16xx E-ink Display Driver (tinydrm)

This repository provides a Linux kernel `tinydrm` driver for e-paper display panels based on the Solomon SSD16xx family controllers (e.g., SSD1683, SSD1680, SSD1673).

**Important Note on Contribution**: The core of this driver is based on a [patch series by Devarsh Thakkar from Texas Instruments](https://lore.gitlab.freedesktop.org/drm-ai-reviews/20260430183311.2978142-1-devarsht@ti.com/). **My contribution is specifically adding support and bug fixes for the Waveshare/GoodDisplay 2.7" E-ink panel (GDEY027T91) and the 4.2" E-ink panel (GDEY042T81).**

## Hardware Compatibility Warning 

This driver is designed for panels using the SSD16xx controllers. 

Specifically, it works with the **Waveshare 2.7" E-paper HAT v2.2** (which uses the GDEY027T91 panel).
**It DOES NOT work with the older Waveshare 2.7" E-paper HAT v2.1**, as that version uses a completely different controller (the **IL91874**).

## Features

- **tinydrm integration**: Works as a standard Linux framebuffer (`/dev/fbX`) and DRM device.
- **Support for multiple panels**:
  - 2.7" 176x264 (GDEY027T91) - *Added support*
  - 4.2" 400x300 (GDEY042T81)
- **Flexible Refresh Modes**: Supports Partial, Full, and Fast refresh modes via module parameters or DRM properties.
- **Customizable Clear Behavior**: Options to clear the display on initialization, closing, or disabling.
- **Rotation Support**: Hardware-level rotation (0°, 90°, 180°, 270°).
- **DKMS Support**: Easy installation and automatic rebuilding upon kernel updates.

## Demo

Check out the demo video: `waveshare_2_7_epaper_hat_v2_2_demo.mp4` included in this repository. It shows the driver in action, driving the Waveshare 2.7" E-paper HAT v2.2 on a Raspberry Pi.

## Hardware Connection (Raspberry Pi)

The following table shows the default pinout used in the provided DTS for Raspberry Pi:

| Signal | RPi GPIO | RPi Physical Pin | E-ink Header |
| :--- | :--- | :--- | :--- |
| **VCC** | 3.3V | 1 or 17 | VCC |
| **GND** | GND | 6, 9, 14... | GND |
| **DIN (MOSI)** | GPIO 10 | 19 | DIN |
| **CLK (SCLK)** | GPIO 11 | 23 | CLK |
| **CS (CE0)** | GPIO 8 | 24 | CS |
| **DC** | GPIO 25 | 22 | DC |
| **RST** | GPIO 17 | 11 | RST |
| **BUSY** | GPIO 24 | 18 | BUSY |

## Installation

### 1. Install Prerequisites

Ensure you have the kernel headers and DKMS installed:

```bash
sudo apt update
sudo apt install raspberrypi-kernel-headers dkms device-tree-compiler
```

### 2. Install the Driver via DKMS

DKMS will compile and install the module, ensuring it stays available even after kernel updates.

```bash
# Add the project to DKMS
sudo dkms add .

# Build and install the module
sudo dkms install panel-ssd16xx/1.0
```

The module will be named `my_epaper.ko`.

### 3. Compile and Load the Device Tree Overlay

The driver requires a Device Tree Overlay to inform the kernel about the hardware pins and panel type.

```bash
# Compile the DTS to DTBO
dtc -@ -I dts -O dtb -o ssd16xx.dtbo dts/ssd16xx,gdey027t91.dts

# Copy the DTBO to the overlays directory
sudo cp ssd16xx.dtbo /boot/overlays/
```

To load the overlay on boot, add the following line to `/boot/config.txt` (or `/boot/firmware/config.txt` on newer systems):

```ini
dtoverlay=ssd16xx
```

## Usage

### Loading the Module

The module can be loaded manually with `modprobe` (if installed via DKMS) or `insmod`:

```bash
sudo modprobe my_epaper
```

### Module Parameters

You can tune the driver behavior using module parameters:

- `rotation`: `-1` (use DT), `0`, `90`, `180`, `270`.
- `refresh_mode`: `-1` (default), `0` (partial), `1` (full), `2` (fast).
- `clear_on_init`: `-1` (disabled), `0` (partial), `1` (full), `2` (fast).
- `color_mode`: `-1` (default), `0` (black-white), `1` (3-color).

Example:
```bash
sudo modprobe my_epaper rotation=90 refresh_mode=0
```

### Testing the Display

Once loaded, a new framebuffer device (usually `/dev/fb1`) should appear. You can test it by clearing it or sending an image:

```bash
# Clear the screen (if supported by your tools)
cat /dev/zero > /dev/fb1

# Use con2fbmap to map a console to it (optional)
sudo con2fbmap 1 1
```

## Credits

- Original Driver by Devarsh Thakkar <devarsht@ti.com> (Texas Instruments).
- Refined and updated by mkq for GoodDisplay/Waveshare panels.

## License

GPL-3.0-or-later
