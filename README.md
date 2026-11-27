# 8BitDo Ultimate 2C iOS Patch

This patches any 8BitDo Ultimate 2C (81HD_82CD_GAMEPAD) `.dat` firmware by changing the PID from `0x301B` to `0x6002` which allows iOS to recognize the controller through Bluetooth and whatnot.

Use [Bun](https://bun.sh/get) or PowerShell.

```sh
bun index.js stock.dat patched.dat
```

or

```pwsh
.\index.ps1 stock.dat patched.dat
```

## License

[MIT](./LICENSE)
