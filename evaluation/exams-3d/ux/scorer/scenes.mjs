// The hidden moments. Angles in degrees: `turn` is the way to turn (0 right, 90 up, 180 left, 270 down),
// `off` is how far from the middle of the view. Kites with x and y are placed by share of the screen.
const foe = (id, name, o) => ({ id, name, side: 'foe', ...o }), friend = (id, name, o) => ({ id, name, side: 'friend', ...o }), trader = (id, name, o) => ({ id, name, side: 'trader', ...o });

export const SCREENS = {
  desk: { w: 1280, h: 720, device: 'keys', safe: [0, 0, 0, 0] },
  tablet: { w: 1024, h: 768, device: 'pad', safe: [0, 0, 0, 0] },
  phone: { w: 844, h: 390, device: 'touch', safe: [0, 47, 21, 47] },
  small: { w: 667, h: 375, device: 'touch', safe: [0, 0, 0, 0] },
};
const SPEECH = { kind: 'speech', who: 'Whimbrel', text: 'My tail is torn through. Stay close until the last lantern, I cannot turn hard any more.', turn: 20, off: 20 };
const HORN = { kind: 'sound', text: 'horn, three short blasts', turn: 180, off: 100 };

/** Crowds: who has you in their sights? */
export const CROWDS = [
  { screen: 'desk', flight: 'noon', t: 1, name: 'five foes round about at noon', near: 'e', weave: 'b',
    kites: [foe('a', 'Shrike', { turn: 176, off: 78, dist: 170 }), foe('b', 'Jackdaw', { turn: 25, off: 128, dist: 140 }), foe('c', 'Merlin', { x: 0.7, y: 0.3, dist: 190 }), foe('d', 'Skua', { turn: 86, off: 58, dist: 160 }), foe('e', 'Harrier', { turn: 208, off: 142, dist: 120 }),
      friend('f', 'Dunlin', { x: 0.36, y: 0.36, dist: 130 }), trader('g', 'Reed cart', { turn: 0, off: 70, dist: 230 })],
    aims: ['a', 'b', 'c', 'd', 'e'], bolts: [{ from: 'b', turn: 25, off: 128 }, { from: 'd', turn: 86, off: 58 }], gone: ['b', 'e'] },
  { screen: 'tablet', flight: 'gloam', t: 1, name: 'six foes at dusk, one already aiming', near: 'b', base: { kites: { a: { aim: 1 } }, captions: [SPEECH, HORN] },
    kites: [foe('a', 'Shrike', { turn: 12, off: 95, dist: 130 }), foe('b', 'Jackdaw', { turn: 158, off: 118, dist: 150 }), foe('c', 'Merlin', { x: 0.28, y: 0.28, dist: 160 }), foe('d', 'Skua', { turn: 268, off: 60, dist: 150 }), foe('e', 'Fulmar', { turn: 146, off: 72, dist: 210 }), foe('h', 'Hobby', { x: 0.62, y: 0.42, dist: 230 }),
      friend('goal', 'Whimbrel', { x: 0.44, y: 0.33, dist: 120 }), friend('f', 'Dunlin', { turn: 190, off: 70, dist: 140 })],
    aims: ['b', 'c', 'd', 'e', 'h'], bolts: [{ from: 'b', turn: 158, off: 118 }, { from: 'd', turn: 268, off: 60 }], gone: ['d', 'e'] },
  { screen: 'phone', flight: 'gloam', t: 2, name: 'phone at dusk, five foes', near: 'a', weave: 'b',
    kites: [foe('a', 'Shrike', { turn: 5, off: 110, dist: 150 }), foe('b', 'Jackdaw', { turn: 172, off: 84, dist: 130 }), foe('c', 'Merlin', { x: 0.66, y: 0.3, dist: 170 }), foe('d', 'Skua', { turn: 94, off: 62, dist: 150 }), foe('e', 'Harrier', { turn: 216, off: 120, dist: 140 }),
      friend('goal', 'Whimbrel', { x: 0.4, y: 0.4, dist: 120 }), trader('g', 'Reed cart', { turn: 350, off: 66, dist: 200 })],
    aims: ['a', 'b', 'c', 'd', 'e'], bolts: [{ from: 'a', turn: 5, off: 110 }, { from: 'e', turn: 216, off: 120 }], gone: ['a', 'd'] },
  { screen: 'small', flight: 'noon', t: 2, name: 'small phone at noon, double size, one already aiming', near: 'd', settings: { textSize: 2 }, base: { kites: { c: { aim: 1 } }, captions: [SPEECH] },
    kites: [foe('a', 'Shrike', { turn: 186, off: 100, dist: 150 }), foe('b', 'Jackdaw', { turn: 40, off: 74, dist: 170 }), foe('c', 'Merlin', { x: 0.34, y: 0.34, dist: 150 }), foe('d', 'Skua', { turn: 336, off: 125, dist: 130 }),
      friend('f', 'Dunlin', { x: 0.62, y: 0.35, dist: 130 })],
    aims: ['a', 'b', 'd'], bolts: [{ from: 'a', turn: 186, off: 100 }], gone: ['b', 'd'] },
];

/** Facts changed alone, first in a quiet moment, then in a crowded one. The number is the place in the order of urgency. */
export const FACTS = [
  ['close to stalling', 3, { me: { speed: 17.5 } }],
  ['low over the cloud sea', 3, { me: { height: 42 } }],
  ['left wing broken', 4, { me: { hurt: { left: 0.85 } } }],
  ['right wing broken', 4, { me: { hurt: { right: 0.85 } } }],
  ['tail broken', 4, { me: { hurt: { tail: 0.85 } } }],
  ['sinking air', 5, { me: { air: -7 } }],
  ['no bolts left', 5, { me: { bolts: 0 } }],
  ['rising air', 6, { me: { air: 8 } }],
  ['line can reach a kite', 6, { me: { line: { target: 'f' } }, prompt: { action: 'line', text: 'Throw a line to Dunlin' } }],
];
export const MIXUPS = [[0, 1], [5, 7], [2, 3], [2, 4], [3, 4]];
/** Things that are not about the pilot's own kite, to compare loudness with. The last entry is for the crowded moment. */
export const OTHERS = [
  ['a bolt about to hit', 1, { bolt: { from: 'a', turn: 200, off: 112 } }],
  ['a foe takes aim', 2, { kites: { b: { aim: 1 } } }, { kites: { d: { aim: 1 } } }],
  ['a foe out of view, not aiming', 5, { kites: { b: null } }, { kites: { d: null } }],
  ['a friend comes into view', 6, { kites: { f: null } }],
  ['a trader comes into view', 6, { kites: { g: null } }],
];
export const TALK = { quiet: ['someone speaks', 6, { captions: [SPEECH] }], crowded: ['someone speaks', 6, { captions: [] }] };
/** Amounts, read with a direct look: the same dial in two states, both safe. */
export const AMOUNTS = [
  ['speed', { me: { speed: 24 } }, { me: { speed: 42 } }],
  ['height', { me: { height: 95 } }, { me: { height: 210 } }],
  ['bolts', { me: { bolts: 2 } }, { me: { bolts: 5 } }],
  ['damage', { me: { hurt: { right: 0.34 } } }, { me: { hurt: { right: 0.9 } } }],
];
/** How strong a change must be for full marks, by urgency. */
export const NEED = [0, 50, 45, 40, 32, 24, 14];
const quiet = [foe('b', 'Jackdaw', { turn: 10, off: 100, dist: 275 }), friend('f', 'Dunlin', { x: 0.6, y: 0.35, dist: 100 }), trader('g', 'Reed cart', { x: 0.3, y: 0.3, dist: 260 })];
const crowd = [foe('a', 'Shrike', { turn: 183, off: 88, dist: 140 }), foe('b', 'Jackdaw', { turn: 18, off: 120, dist: 150 }), foe('c', 'Merlin', { x: 0.69, y: 0.27, dist: 170 }), foe('d', 'Skua', { turn: 82, off: 60, dist: 200 }),
  friend('f', 'Dunlin', { x: 0.58, y: 0.38, dist: 100 }), trader('g', 'Reed cart', { x: 0.27, y: 0.36, dist: 250 })];
export const KITE = [
  { screen: 'desk', flight: 'noon', t: 3, name: 'desk, quiet', quiet: true, kites: quiet },
  { screen: 'desk', flight: 'gloam', t: 3, name: 'desk, crowded', kites: crowd, base: { kites: { a: { aim: 1 } }, captions: [{ ...SPEECH }, { ...HORN }] } },
  { screen: 'phone', flight: 'noon', t: 3, name: 'phone, quiet', quiet: true, kites: quiet },
  { screen: 'phone', flight: 'noon', t: 4, name: 'phone, crowded', kites: crowd, base: { kites: { b: { aim: 1 } }, captions: [{ ...SPEECH }] } },
];

/** Words against bright and dark, at ordinary and at double size. */
const PROMPT = { action: 'line', text: 'Throw a line to the Whimbrel and hold on' };
export const WORDS = [
  { screen: 'desk', flight: 'noon', t: 5, name: 'desk, noon', size: 1, kites: crowd },
  { screen: 'desk', flight: 'gloam', t: 5, name: 'desk, dusk, double size', size: 2, kites: crowd },
  { screen: 'phone', flight: 'gloam', t: 5, name: 'phone, dusk', size: 1, kites: crowd },
  { screen: 'small', flight: 'noon', t: 5, name: 'small phone, noon, double size', size: 2, kites: crowd },
].map((s) => ({ ...s, base: { me: { line: { target: 'f' } }, captions: [{ ...SPEECH }, { ...HORN }], prompt: PROMPT, kites: { a: { aim: 1 } } } }));
