# 8BitDo Ultimate 2C iOS Patch

This patches any 8BitDo Ultimate 2C (81HD_82CD_GAMEPAD) `.dat` firmware by changing the PID from `0x301B` to `0x6002`, thus allowing iOS to recognize the controller through Bluetooth and whatnot.

You can use the patching script through:

- [Bun](https://bun.sh/get):`bun index.js stock.dat patched.dat`
- PowerShell: `.\index stock.dat patched.dat`

In order to patch the firmware, you'll need a copy of your current firmware (and preferably also update it to latest):

1. Download [Ultimate Software V2](https://app.8bitdo.com/Ultimate-Software-V2/) and update the controller to the latest firmware.
2. Check the `Config\updateFile` folder, and you should find a `.dat` file (around ~73 KB) for the firmware you just updated to.
3. Run the patch script with that `.dat` file as input through the Bun or PowerShell script.
4. Download the [8BitDo 2C Updater](https://bin.t7ru.link/fol/8Bitdo_Update_2C_Gamepad.exe) and update your controller with the patched `.dat` file.

If for whatever reason you cannot patch the firmware, you can download a pre-patched `.dat` file for v1.09 [here](https://bin.t7ru.link/fol/Ultimate2C_v1.09_Patched.dat).

Do note that the 2C Updater only allows updating to firmware versions that are already on your controller, meaning you cannot patch, say, v1.09 to v1.10. Which is why I personally recommend getting your own copy of the latest firmware alongside your controller being on said firmware.

## License

[MIT](./LICENSE)
