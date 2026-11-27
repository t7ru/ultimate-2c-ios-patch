#!/usr/bin/env bun

const OUTER = 28;
const SIZE_OFF = 0x18;

function setU32le(buf, off, val) {
	new DataView(buf.buffer, buf.byteOffset + off, 4).setUint32(
		0,
		val >>> 0,
		true,
	);
}

function patchImage(image) {
	const hits = [];
	for (
		let i = image.indexOf(0x02);
		i !== -1 && i <= image.length - 3;
		i = image.indexOf(0x02, i + 1)
	) {
		if (image[i + 1] === 0xc8 && image[i + 2] === 0x2d) hits.push(i);
	}
	if (hits.length !== 1) {
		throw new Error(`expected one PnP ID (02 c8 2d), found ${hits.length}`);
	}

	const pidOff = hits[0] + 3;
	const pid = image[pidOff] | (image[pidOff + 1] << 8);
	if (pid === 0x6002) {
		console.log(`already iOS PID 0x6002 @ 0x${pidOff.toString(16)}`);
	} else if (pid === 0x301b) {
		image[pidOff] = 0x02;
		image[pidOff + 1] = 0x60;
		console.log(`patched PID 0x301B -> 0x6002 @ 0x${pidOff.toString(16)}`);
	} else {
		throw new Error(
			`unexpected PID @ 0x${pidOff.toString(16)}: 0x${pid.toString(16).padStart(4, "0")}`,
		);
	}

	const body = image.subarray(0, image.length - 4);
	setU32le(image, image.length - 4, Bun.hash.crc32(body) ^ 0xffffffff);
	if (Bun.hash.crc32(image) !== 0xffffffff) {
		throw new Error("image CRC residual is not 0xffffffff");
	}
}

const [input, output] = Bun.argv.slice(2);
if (!input || !output) {
	console.error("usage: bun tools/patch_ios.js <input.dat> <output.dat>");
	process.exit(1);
}

const src = Bun.file(input);
if (!(await src.exists())) throw new Error(`not found: ${input}`);

const raw = await src.bytes();
if (raw.length < OUTER + 0x20) throw new Error("file too small");

const imageSize = new DataView(raw.buffer, OUTER + SIZE_OFF, 4).getUint32(
	0,
	true,
);
if (OUTER + imageSize > raw.length) throw new Error("image_size exceeds file");

const magic = new TextDecoder().decode(raw.subarray(OUTER + 8, OUTER + 13));
if (magic !== "KNLTP") {
	throw new Error(`not a 2C pad image (magic ${JSON.stringify(magic)})`);
}

patchImage(raw.subarray(OUTER, OUTER + imageSize));

await Bun.write(output, raw);
console.log(`wrote ${output} (${raw.length} bytes)`);
