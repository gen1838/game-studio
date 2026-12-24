// Reads the PNG files that Chromium writes (8 bit RGB or RGBA, not interlaced).
import zlib from 'node:zlib';

export function decode(buf) {
  let at = 8, w = 0, h = 0, bytes = 4;
  const parts = [];
  while (at < buf.length) {
    const len = buf.readUInt32BE(at), type = buf.toString('latin1', at + 4, at + 8), data = buf.subarray(at + 8, at + 8 + len);
    if (type === 'IHDR') {
      w = data.readUInt32BE(0); h = data.readUInt32BE(4);
      if (data[8] !== 8 || ![2, 6].includes(data[9]) || data[12]) throw new Error('unexpected PNG');
      bytes = data[9] === 6 ? 4 : 3;
    } else if (type === 'IDAT') parts.push(data);
    at += len + 12;
  }
  const raw = zlib.inflateSync(Buffer.concat(parts)), row = w * bytes, px = new Uint8Array(w * h * 3);
  let prev = new Uint8Array(row), cur = new Uint8Array(row);
  for (let y = 0, p = 0, o = 0; y < h; y++) {
    const f = raw[p++];
    for (let i = 0; i < row; i++) {
      const a = i >= bytes ? cur[i - bytes] : 0, b = prev[i], c = i >= bytes ? prev[i - bytes] : 0;
      let v = raw[p++];
      if (f === 1) v += a; else if (f === 2) v += b; else if (f === 3) v += (a + b) >> 1;
      else if (f === 4) { const q = a + b - c, pa = Math.abs(q - a), pb = Math.abs(q - b), pc = Math.abs(q - c); v += pa <= pb && pa <= pc ? a : pb <= pc ? b : c; }
      cur[i] = v;
    }
    for (let i = 0; i < row; i += bytes) { px[o++] = cur[i]; px[o++] = cur[i + 1]; px[o++] = cur[i + 2]; }
    [prev, cur] = [cur, prev];
  }
  return { w, h, px };
}
