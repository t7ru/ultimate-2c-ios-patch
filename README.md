# 8BitDo Ultimate 2C iOS Patch

This patches any 8BitDo Ultimate 2C (81HD_82CD_GAMEPAD) `.dat` firmware by changing the PID from `0x301B` to `0x6002` which allows iOS to recognize the controller through Bluetooth and whatnot.

Requires [Bun](https://bun.sh/get).

```
bun index.js stock.dat patched.dat
```

## License

[MIT](./LICENSE)
