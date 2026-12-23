// A lounger's sheet (Sasha's 6 x 3 grid of 48 px cells, the frames in the JSON's order) into
// the game's one-row sheets: <name>_poses (all 17 frames, in that order) and <name>_walk
// (walk_1..4). The row under the feet (y 47) is empty in every cell; it is dropped so the
// feet stand on the bottom row.
// usage: node assets/drafts/characters/critters/lenox/split.mjs [lenox]
import { readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { readPng, writePng } from '../../portraits/png.mjs';

const name = process.argv[2] ?? 'lenox';
const here = fileURLToPath(new URL(`../${name}/`, import.meta.url));
const out = fileURLToPath(new URL('../../../../../src/drafts/aps-godot/sprites/critters/', import.meta.url));
const sheet = JSON.parse(readFileSync(`${here}${name}_spritesheet.json`, 'utf8'));
const im = readPng(here + sheet.image);
const cell = sheet.cell_px, h = cell - 1;

const POSES = {
  poses: Object.keys(sheet.frames),
  walk: ['walk_1', 'walk_2', 'walk_3', 'walk_4'],
};

for (const [pose, frames] of Object.entries(POSES)) {
  const w = cell * frames.length, rgba = Buffer.alloc(w * h * 4);
  frames.forEach((frame, i) => {
    const f = sheet.frames[frame];
    for (let x = 0; x < cell; x++) {
      if (im.data[((f.y + cell - 1) * im.w + f.x + x) * 4 + 3] > 0) throw new Error(`${frame}: the dropped row is not empty`);
      for (let y = 0; y < h; y++) im.data.copy(rgba, (y * w + i * cell + x) * 4, ((f.y + y) * im.w + f.x + x) * 4, ((f.y + y) * im.w + f.x + x) * 4 + 4);
    }
  });
  writePng(`${out}${name}_${pose}.png`, w, h, rgba);
  console.log(`${name}_${pose}.png ${w}x${h} (${frames.join(' ')})`);
}
