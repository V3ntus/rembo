<p align=center>

<h1>rembo</h1>

<h3>General purpose radio application for Raspberry Pi and HackRF.</h3>

</p>

Designed for mobile radio spectrum analysis, decoding, and demodulation.

## Install

> Note:
> This is a NUI application which requires some sort of touchscreen or display for the Raspberry Pi.
> I have built this project with the [7" Touch Display 2](https://www.raspberrypi.com/products/touch-display-2/). 

Built on [`flutter-pi`](https://github.com/ardera/flutter-pi). Follow the instructions for building
the flutter-pi engine on your Raspberry Pi: [[here]](https://github.com/ardera/flutter-pi#-building-flutter-pi-on-the-raspberry-pi)
> Make sure you install dependencies for `gstreamer`:
> ```bash
> sudo apt install libgstreamer1.0-dev libgstreamer-plugins-base1.0-dev libgstreamer-plugins-bad1.0-dev gstreamer1.0-plugins-base gstreamer1.0-plugins-good gstreamer1.0-plugins-ugly gstreamer1.0-plugins-bad gstreamer1.0-libav gstreamer1.0-alsa
> ```

> Ensure `pulseaudio` is not present on your Raspberry Pi, flutter-pi uses ALSA.

> Also ensure that **no desktop environment** is running on your Raspberry Pi. That may also include
> any compositors or X11 servers. This interferes with the Flutter embedded engine.

Then install [`flutterpi_tool`](https://github.com/ardera/flutterpi_tool) on your *development machine*:
```bash
flutter pub global activate flutterpi_tool
```
