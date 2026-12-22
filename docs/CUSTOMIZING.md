# How the game fits together

Press F5 to run `scenes/world/world.tscn`. It holds the ship, the player and the
HUD. The ship never moves: planets are loaded in around it when you land.

```
World
├── Objects            Y-sort ON: lower on screen = drawn in front
│   ├── Ship           walls, door, helm
│   ├── Player
│   ├── (pallets on board)
│   └── (the planet you're on)
└── HUD
```

## Planets

Each planet has two files:

- `data/planets/<name>.tres`: name, color, **Map Position** and its **Economy**
- `scenes/planets/<name>.tscn`: the place you walk around in

**Distances:** travel time comes from Map Position. The closest two planets take 10
seconds, the furthest two take 30, and everything else lands in between.

See [Economy](#economy) for stock and prices.

### Adding a planet

1. Duplicate a scene in `scenes/planets/` and change the layout.
2. Duplicate a file in `data/planets/`, then set its name, position, economy
   and **Scene**.
3. Open `data/galaxy.tres` and add the new file to **Planets**.

A planet scene needs:

- `Floor`: a ColorRect covering the ground. The helper only finds its way inside it.
- `Dock`: a Marker2D where the ship's door goes. The ship extends to the right of it,
  so leave a gap in the wall on its left, 60 pixels above and below it.
- `Objects`: with **Y Sort Enabled**. Walls, shops and anything else that stands up
  go in here.
- **Y Sort Enabled** on the root node too.

## Placing things

Drag these from `scenes/props/` onto a planet's `Objects` node:

- `wall_block.tscn`: set **Size** (what you bump into), **Height** and **Color**.
- `shop.tscn`: set **Shop Name**. It trades whatever the planet has. Leave room for
  the yellow pad.
- `price_station.tscn`: shows every planet's prices.

`safe_zone.tscn` (no shooting inside) goes on the planet's root node, not in `Objects`.

## Economy

Prices come from stock. An empty planet pays 1.35x a goods' price and a full one 0.7x.
Every sale lowers the price there by about 3%, and every purchase raises it.

Each planet file has two lists:

- **Start Stock**: pallets there when the match starts. 0 means none for sale, 20 is full.
- **Net Per Minute**: pallets made (+) or used up (-) every minute. Production stops
  when storage is full, and consumption stops when it's empty.

Each kind of goods should add up to 0 across all planets. Godot prints a warning at
the start if one doesn't.

Settings for the whole economy are at the top of `scenes/world/market.gd`: `STORAGE`
(20), `PRICE_WHEN_EMPTY` (1.35) and `PRICE_WHEN_FULL` (0.7). A smaller storage makes prices
move faster.

**Pacing:** the gap between those two prices decides how fast players get rich. A wider
gap is faster. The current numbers aim for a helper or forklift after 2-3 rounds of
selling and Glorp Gems after 10-15.

**Good and bad planets:** a planet that mostly uses things up (Planet 3) pays well but
has little worth buying. One that mostly makes things (Planet 2) is the opposite.

The price station shows production and consumption for balancing. To hide them, set
`SHOW_NET_PER_MINUTE` to `false` in `scenes/props/price_station.gd`.

## Loan, helper and forklift

| What | Where to change it |
|---|---|
| Starting money | **Money** on the Player |
| Starting loan | **Owed** on the Player's `Loan` node |
| Interest and loan limit | top of `scenes/player/loan.gd` |
| Loan amounts to pick from | top of `scenes/props/loan_office.gd` |
| Helper price / walking speed | `scenes/props/staff_office.gd` / **Speed** in `helper.tscn` |
| Forklift price / speed / pallets | `scenes/props/mechanic.gd` / **Speed** in `forklift.tscn` / `CAPACITY` in `forklift.gd` |

To put one of these shops on a planet, drag `loan_office.tscn`, `staff_office.tscn` or
`mechanic.tscn` onto its `Objects` node. Then add it to **Services** in the planet's
file, which is the text shown at the helm. The mechanic needs free space below it for
the new forklift.

## Goods

Each kind is a file in `data/goods/` with a name, price and color. Files are listed in
name order. To add one, duplicate a file, then add it to the two lists on each planet.

## Using your own art

Everything you see is a colored block called `Body`. To replace one, open the
object's scene, delete `Body`, and add a **Sprite2D** also named `Body`. Line it up so
the object's feet sit at the origin (0, 0).

- **Pallets** are tinted with their goods' color, so a light sprite works best.
- **The gun** is the `Block` inside the player's `Gun` node.
- **Walls** are the exception: they resize their block, so they need it to stay a
  ColorRect. For drawn walls and floors, use a **TileMapLayer** inside `Objects`.
