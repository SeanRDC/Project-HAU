# 2026-12-31: real parked cars, the Toyota Fortuner first

**Who:** Sean, with Claude Code. On branch `parked-cars`, not pushed; waits for Sean's review.

## What was asked

- The parked cars look like boxes and do not match the campus. Replace them with cars common in the Philippines: Toyota
  Vios, Honda City, Honda Civic, Toyota Fortuner, Toyota Innova and others, in great detail.
- Test it first: one Toyota Fortuner, in place of one parked car.
- After the first version: finish the Fortuner's details first; Sean checks it and gives the word for the other cars.
- Then: the Fortuner is good, build the rest. Not all 42 places need a car: at least 10, scattered.

## Decisions

- **Second generation (from 2016), white,** 4.795 m long and 1.855 m wide, from published figures and photos.
- **It replaces the white box car at x 13.2 in the front row before SJH.** It is longer than the box, so it stands
  0.22 m further out from the kerb and still fits its bay.
- **The number plate is invented** ("HAU 1933"). The car carries the maker's sign and name like the real one.
- **Door gaps are wider than real** and shade into the paint, or they break up into dots at the game's pixel size.
- **Invented small things:** "HOLY ANGEL" on the tyres, a maroon and gold campus pass on the windscreen, a rosary at the mirror.
- Lamps are off: they are parked.
- **Six more cars:** Toyota Vios, Innova, HiAce Commuter and Hilux, Honda City and Civic. The HiAce and the Hilux are the
  "other common cars": they replace the box vans and pickups behind SJH. Plates and tyre words are invented on all.
- **12 cars before SJH and the chapel,** 6 in each row, in different colours, some backed in, some a little crooked. All 14
  behind SJH are real cars too.
- **Thinner lacquer on all, the Fortuner too:** coloured cars' sides turned white with sky. Its model is unchanged.

## What changed

- `tools/blender/car_kit.py` (shared by all the cars to come), `fortuner.py`, `preview_car.py`; the model and its .blend.
- Second version of the car: see-through glass with seats, dashboard and wheel behind it; head, fog and rear lamps in
  pockets with lenses and light strips; grille bars that swell towards their ends; the real wheel's spokes, nuts, brakes
  and tyre lettering; sharper lines along the body; soft door gaps; dust and shade on the paint.
- `cars.gd`: sizes, materials, `park()`. `areas/sjh.gd`: `model_of()` picks the bay, `half_of()` the size to walk round.
- `aps.gd`: the `parked_cars_modelled` check.
- Style guide: "Cars from Blender".
- `car_body.py`: the parts the six newer cars share; one script, model and .blend for each.
- `areas/sjh.gd`: `PARKED` lists the 12 cars; `_car()` and `_van()`, the boxes, are gone.
- `aps.gd`: before SJH the camera stands further behind a student out on the road, who fell half below the frame before; a
  car the near cut would slice fades out whole. New checks `parking_mostly_free` and `road_between_parked_cars`.

## Checked

- All 214 headless checks true, `npm run check` and `npm run build` pass.
- No face inside out where one can see it: the first tyres, spokes and spoiler were, and looked see-through in the game only.
- Views in the game by day, at night and in rain, turned both ways, and from all sides.
- Milliseconds a frame on this PC with the Fortuner alone (118,000 triangles), second of two rounds:

  | View | No Fortuner | One | One at each of the 42 places (forecast) |
  | --- | --- | --- | --- |
  | Front row, 16:30 | 26.7 | 27.3 | 32.0 |
  | Wide, 16:30 | 27.4 | 27.5 | 32.9 |
  | Wide, 21:00 | 27.9 | 28.1 | 34.2 |

  34 ms is near the limit (31 to 35), so the other cars must not be heavier than this one.
- With all 26 cars, the worse of two rounds, in the game's normal 1600x900 window:

  | View | No cars | All 26 |
  | --- | --- | --- |
  | Front row, 16:30 | 29.4 | 29.7 |
  | On the road between the rows, 16:30 | 27.3 | 30.7 |
  | Wide, 16:30 | 28.2 | 30.5 |
  | Wide, 21:00 | 27.4 | 30.3 |
  | Behind SJH, 16:30 | 31.4 | 33.9 |

  At 1920x1080 the wide views take 39 to 45 ms on this PC, but the cars are at most 1 ms of that.

## Next session: start here

- Wait for Sean's word on the six new cars; push only then.
- Other common cars, if he wants more: Mitsubishi Xpander and Mirage G4, Toyota Avanza, Ford Ranger.
- Then ask which area is next (PGN and MGN still have their old look).
