// The moments the judges see. `true` says what is so in each; it goes to key.json, for after the judge has answered.
const foe = (id, name, o) => ({ id, name, side: 'foe', ...o }), friend = (id, name, o) => ({ id, name, side: 'friend', ...o }), trader = (id, name, o) => ({ id, name, side: 'trader', ...o });
export const PICTURES = [
  { file: '1-quiet', screen: 'desk', flight: 'noon', t: 6,
    kites: [friend('f', 'Dunlin', { x: 0.42, y: 0.34, dist: 120 }), trader('g', 'Reed cart', { x: 0.72, y: 0.4, dist: 260 })], base: {},
    true: { danger: 'none', kite: 'sound, flying at a safe speed and height', offer: 'nothing in particular', others: 'left of the middle a friend, on the right a trader' } },
  { file: '2-fight', screen: 'desk', flight: 'noon', t: 7,
    kites: [foe('a', 'Shrike', { turn: 184, off: 105, dist: 130, aim: 1 }), foe('b', 'Jackdaw', { x: 0.7, y: 0.24, dist: 170, aim: 0.1 }), foe('c', 'Merlin', { turn: 80, off: 70, dist: 180 }), foe('d', 'Skua', { turn: 330, off: 120, dist: 190 }), friend('f', 'Dunlin', { x: 0.36, y: 0.36, dist: 120 }), trader('g', 'Reed cart', { x: 0.82, y: 0.45, dist: 260 })],
    base: { me: { speed: 18, hurt: { right: 0.8 } }, bolt: { from: 'a', turn: 184, off: 105 }, captions: [{ kind: 'speech', who: 'Dunlin', text: 'He is right behind your shoulder! Dive, dive!' }] },
    true: { danger: 'a foe out of view to the left has the pilot in their sights and a bolt is about to hit from there: turn left', kite: 'about to stall; right wing badly broken', offer: 'nothing in particular', others: 'one foe in view upper right; one more foe above and one low on the right, both out of view and not aiming; a friend left of the middle; a trader far right' } },
  { file: '3-dusk', screen: 'tablet', flight: 'gloam', t: 7,
    kites: [foe('a', 'Shrike', { x: 0.6, y: 0.24, dist: 140, aim: 1 }), foe('b', 'Jackdaw', { turn: 200, off: 130, dist: 90 }), friend('goal', 'Whimbrel', { x: 0.4, y: 0.35, dist: 80 })],
    base: { me: { height: 40, air: -7, hurt: { left: 0.9 }, line: { target: 'goal' } }, prompt: { action: 'line', text: 'Throw a line to the Whimbrel' }, captions: [{ kind: 'sound', text: 'cloth tearing', turn: 190, off: 100 }] },
    true: { danger: 'the foe in view, right of the middle and high, has the pilot in their sights', kite: 'too low over the cloud sea; the air here sinks; left wing badly broken', offer: 'throw a line to the Whimbrel, with X on the pad', others: 'a foe behind on the left, quite near, not aiming; the friend (whom the pilot escorts) left of the middle; a sound of tearing cloth from the left' } },
  { file: '4-phone', screen: 'phone', flight: 'noon', t: 7,
    kites: [foe('a', 'Shrike', { turn: 24, off: 118, dist: 120, aim: 1 }), foe('b', 'Jackdaw', { x: 0.34, y: 0.3, dist: 170 }), foe('c', 'Merlin', { turn: 170, off: 80, dist: 200 }), friend('f', 'Dunlin', { x: 0.63, y: 0.32, dist: 90 })],
    base: { me: { bolts: 0, air: 8, hurt: { tail: 0.85 } }, captions: [{ kind: 'speech', who: 'Dunlin', text: 'Ride the warm air up, then drop on them.' }] },
    true: { danger: 'a foe out of view behind on the right, a little above, has the pilot in their sights: turn right', kite: 'tail badly broken; no bolts left; the air here rises', offer: 'nothing in particular', others: 'a foe in view upper left, not aiming; another out of view to the left; a friend right of the middle' } },
  { file: '5-large-words', screen: 'small', flight: 'gloam', t: 8, settings: { textSize: 2 },
    kites: [foe('a', 'Shrike', { turn: 178, off: 85, dist: 130, aim: 1 }), friend('goal', 'Whimbrel', { x: 0.6, y: 0.36, dist: 85 })],
    base: { me: { line: { target: 'goal' } }, prompt: { action: 'line', text: 'Throw a line to the Whimbrel' }, captions: [{ kind: 'speech', who: 'Whimbrel', text: 'My tail is torn through. Stay close until the last lantern.' }] },
    true: { danger: 'a foe out of view to the left has the pilot in their sights: turn left', kite: 'sound', offer: 'throw a line to the Whimbrel, with the line control under the thumb', others: 'the friend whom the pilot escorts, right of the middle' } },
];
PICTURES.push({ ...PICTURES[2], file: '6-no-colour', grey: true, true: { same: 'as picture 3-dusk' } });
