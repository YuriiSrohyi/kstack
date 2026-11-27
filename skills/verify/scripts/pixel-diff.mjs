#!/usr/bin/env node
// Compares two PNG screenshots pixel by pixel.
//   node pixel-diff.mjs <baseline.png> <after.png> [diff.png]
// Prints the differing pixel count and their bounding box, and writes a diff image (the baseline
// dimmed, differing pixels red) when a third path is given. Exit 0: identical. Exit 1: any pixel
// differs, or the sizes differ. Exit 2: bad input. Plain node, no dependencies.
import { readFileSync, writeFileSync } from "node:fs";
import { inflateSync, deflateSync } from "node:zlib";

const [a, b, out] = process.argv.slice(2);
if (!a || !b) {
  console.error("usage: pixel-diff.mjs <baseline.png> <after.png> [diff.png]");
  process.exit(2);
}

function decode(path) {
  const buf = readFileSync(path);
  if (buf.readUInt32BE(0) !== 0x89504e47) throw new Error(`${path}: not a PNG`);
  let pos = 8, width, height, depth, colorType, interlace, palette, trns;
  const idat = [];
  while (pos < buf.length) {
    const len = buf.readUInt32BE(pos);
    const type = buf.toString("latin1", pos + 4, pos + 8);
    const data = buf.subarray(pos + 8, pos + 8 + len);
    if (type === "IHDR") {
      width = data.readUInt32BE(0);
      height = data.readUInt32BE(4);
      depth = data[8];
      colorType = data[9];
      interlace = data[12];
    } else if (type === "PLTE") palette = data;
    else if (type === "tRNS") trns = data;
    else if (type === "IDAT") idat.push(data);
    else if (type === "IEND") break;
    pos += 12 + len;
  }
  if (depth !== 8 || interlace !== 0) throw new Error(`${path}: only 8-bit, non-interlaced PNGs`);
  const channels = { 0: 1, 2: 3, 3: 1, 4: 2, 6: 4 }[colorType];
  if (!channels) throw new Error(`${path}: unknown color type ${colorType}`);
  const raw = inflateSync(Buffer.concat(idat));
  const stride = width * channels;
  const px = Buffer.alloc(stride * height);
  for (let y = 0; y < height; y++) {
    const filter = raw[y * (stride + 1)];
    const line = raw.subarray(y * (stride + 1) + 1, (y + 1) * (stride + 1));
    const cur = px.subarray(y * stride, (y + 1) * stride);
    const prev = y > 0 ? px.subarray((y - 1) * stride, y * stride) : null;
    for (let i = 0; i < stride; i++) {
      const left = i >= channels ? cur[i - channels] : 0;
      const up = prev ? prev[i] : 0;
      const upLeft = prev && i >= channels ? prev[i - channels] : 0;
      let v = line[i];
      if (filter === 1) v += left;
      else if (filter === 2) v += up;
      else if (filter === 3) v += (left + up) >> 1;
      else if (filter === 4) {
        const p = left + up - upLeft;
        const pa = Math.abs(p - left), pb = Math.abs(p - up), pc = Math.abs(p - upLeft);
        v += pa <= pb && pa <= pc ? left : pb <= pc ? up : upLeft;
      }
      cur[i] = v & 0xff;
    }
  }
  const rgba = Buffer.alloc(width * height * 4);
  for (let p = 0; p < width * height; p++) {
    const s = p * channels;
    let r, g, bl, al = 255;
    if (colorType === 0) r = g = bl = px[s];
    else if (colorType === 4) { r = g = bl = px[s]; al = px[s + 1]; }
    else if (colorType === 2) { r = px[s]; g = px[s + 1]; bl = px[s + 2]; }
    else if (colorType === 6) { r = px[s]; g = px[s + 1]; bl = px[s + 2]; al = px[s + 3]; }
    else {
      const i = px[s];
      r = palette[i * 3]; g = palette[i * 3 + 1]; bl = palette[i * 3 + 2];
      al = trns && i < trns.length ? trns[i] : 255;
    }
    rgba.set([r, g, bl, al], p * 4);
  }
  return { width, height, rgba };
}

const CRC = new Int32Array(256).map((_, n) => {
  let c = n;
  for (let k = 0; k < 8; k++) c = c & 1 ? 0xedb88320 ^ (c >>> 1) : c >>> 1;
  return c;
});
function crc32(bufs) {
  let c = -1;
  for (const buf of bufs) for (const x of buf) c = CRC[(c ^ x) & 0xff] ^ (c >>> 8);
  return (c ^ -1) >>> 0;
}
function chunk(type, data) {
  const head = Buffer.alloc(8);
  head.writeUInt32BE(data.length, 0);
  head.write(type, 4, "latin1");
  const tail = Buffer.alloc(4);
  tail.writeUInt32BE(crc32([head.subarray(4), data]), 0);
  return Buffer.concat([head, data, tail]);
}
function encode({ width, height, rgba }) {
  const ihdr = Buffer.alloc(13);
  ihdr.writeUInt32BE(width, 0);
  ihdr.writeUInt32BE(height, 4);
  ihdr.set([8, 6, 0, 0, 0], 8);
  const raw = Buffer.alloc((width * 4 + 1) * height);
  for (let y = 0; y < height; y++) rgba.copy(raw, y * (width * 4 + 1) + 1, y * width * 4, (y + 1) * width * 4);
  return Buffer.concat([
    Buffer.from([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a]),
    chunk("IHDR", ihdr),
    chunk("IDAT", deflateSync(raw)),
    chunk("IEND", Buffer.alloc(0)),
  ]);
}

let base, after;
try {
  base = decode(a);
  after = decode(b);
} catch (e) {
  console.error(e.message);
  process.exit(2);
}
if (base.width !== after.width || base.height !== after.height) {
  console.log(`DIFFERENT SIZE: ${a} is ${base.width}x${base.height}, ${b} is ${after.width}x${after.height}`);
  process.exit(1);
}
const { width, height } = base;
const diff = Buffer.alloc(width * height * 4);
let count = 0, x0 = width, y0 = height, x1 = -1, y1 = -1;
for (let p = 0; p < width * height; p++) {
  const i = p * 4;
  const same = base.rgba.readUInt32BE(i) === after.rgba.readUInt32BE(i);
  if (same) {
    const grey = (base.rgba[i] * 0.3 + base.rgba[i + 1] * 0.59 + base.rgba[i + 2] * 0.11) | 0;
    const dim = 255 - ((255 - grey) >> 2);
    diff.set([dim, dim, dim, 255], i);
  } else {
    count++;
    const x = p % width, y = (p / width) | 0;
    x0 = Math.min(x0, x); y0 = Math.min(y0, y); x1 = Math.max(x1, x); y1 = Math.max(y1, y);
    diff.set([255, 0, 0, 255], i);
  }
}
if (out) writeFileSync(out, encode({ width, height, rgba: diff }));
if (count === 0) {
  console.log(`IDENTICAL: 0 of ${width * height} pixels differ (${width}x${height})`);
  process.exit(0);
}
console.log(
  `DIFFERENT: ${count} of ${width * height} pixels differ, in the box x ${x0}..${x1}, y ${y0}..${y1}` +
    (out ? `; diff image ${out}` : ""),
);
process.exit(1);
