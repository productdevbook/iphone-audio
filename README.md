<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/cover-dark.jpg">
  <img src="assets/cover-light.jpg" alt="Hear your iPhone on your Mac." width="100%">
</picture>

<img src="assets/logo-light.jpg#gh-light-mode-only" alt="" width="64">
<img src="assets/logo-dark.jpg#gh-dark-mode-only" alt="" width="64">

# iPhone Audio

Play your iPhone's sound through your Mac's headphones or another audio output over USB.

## Use

1. Connect the iPhone to the Mac with a USB cable. Unlock the iPhone and trust this Mac if asked.
2. Open the app. An iPhone icon appears in the menu bar.
3. If Audio MIDI Setup opens, click **Enable** under your iPhone. The illustrated guide closes when audio is enabled.
4. Play something on the iPhone. You hear it on the Mac.

Enabling iPhone audio stops internet sharing over USB. If you're tethering, connect to the iPhone's Personal Hotspot over Wi-Fi first.

## Menu bar

- **iPhone Volume** adjusts only the iPhone audio. It starts at 100%. **Input Level** shows the incoming signal even when the slider is at zero.
- **Output** follows the Mac's output by default. Choose a device to play only through it. If it disconnects, playback stops until it returns or you choose another output.
- **Open Audio MIDI Setup on Connection** is on by default. Turn it off to plug in without opening Audio MIDI Setup. Choose **Enable iPhone Audio…** when you're ready. If macOS still needs permission, choose **Allow Microphone Access…**.

The app remembers these settings on your Mac.

## Microphone icon

macOS shows the orange microphone icon while the app runs. The app does not use any microphone. macOS counts the iPhone's sound as an input, and it shows this icon for every input.

If your USB microphone has “iPhone” or “iPad” in its name, rename it to avoid a mix-up.

Keep **Mic Mode** on **Standard**. **Voice Isolation** makes music sound bad.

## Permissions

macOS requires **Microphone** access to read the iPhone's sound.

## Build

```sh
./build.sh
```

The app is installed to `~/Applications/iPhone Audio.app`.

## Author

Made by [productdevbook](https://productdevbook.com).

## License

[MIT](LICENSE)
