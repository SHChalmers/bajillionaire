# Customizing the game

Everything in the test room is now placed in the Godot editor, not built in code.
Open `scenes/test_room/test_room.tscn` to see and move it all.

## How a level is organized

```
TestRoom              floor (drawn from floor_rect) + HUD
├── SafeZone          floor markings go here, directly under the room
└── Objects           Y-sort ON: lower on screen = drawn in front
	├── WallBack, WallLeft, Pillar1 ...   (wall_block.tscn)
	├── Shop                              (shop.tscn)
	├── Dummy1 ...                        (target_dummy.tscn)
	└── Player                            (player.tscn)
```

**Rule of thumb:** anything that stands up (walls, shops, crates, characters) goes
under `Objects`. Anything flat on the floor (zones, rugs, markings) goes outside it.

Every standing object has its **origin at its feet / footprint**. That's the point
Y-sort uses, and the point collisions are built around.

## Placing walls

1. In the FileSystem dock, drag `scenes/props/wall_block.tscn` onto the `Objects` node.
2. Move it with the mouse.
3. In the Inspector set **Size** (the footprint on the floor, which is what you collide
   with) and **Height** (how tall it looks).

The collision box follows **Size** automatically.

## Placing shops

1. Drag `scenes/props/shop.tscn` onto `Objects`.
2. In the Inspector:
   - **Shop Name**: the sign text and menu title.
   - **Stock**: drag goods files from `data/goods/` into this list. Leave it
     **empty** to sell every goods type.
   - **Delivery Offset**: where bought pallets appear, relative to the counter.
   - **Counter Size**: the counter's collision footprint.

You can have as many shops as you like, each with a different stock.

## Adding goods

Each goods type is a small file in `data/goods/`:

- **Duplicate one**: right-click a `.tres` file, choose Duplicate, then edit it in
  the Inspector.
- **Or make a new one**: right-click the folder, then Create New → Resource → **Goods**.

The fields are name, price, color, an optional **icon** (shown in the shop menu)
and a description. Shops that sell "everything" pick new goods up automatically.

## Using your own sprites

Every object follows the same convention:

> **Add a child node named `Sprite`** (a Sprite2D or AnimatedSprite2D). The colored
> placeholder drawing turns off by itself.

Steps:

1. Open the object's scene, for example `scenes/props/shop.tscn`.
2. Add a child **Sprite2D**, rename it to `Sprite`, and drag your image into its
   **Texture**.
3. Line the art up so the object's **feet / base sits at the origin** (the
   crosshair). Use the Sprite's **Offset** or **Position**. For a 64×96 character,
   an offset of about `(0, -48)` puts the feet at the origin.
4. Save. Every copy of that object in every level now uses your sprite.

What keeps drawing after you add a sprite:

| Object | Still drawn |
|---|---|
| Player | gun and shadow |
| Target dummy | HP bar (the sprite flashes white when hit) |
| Shop | delivery marking and speech text |
| Pallet | the drag rope |

For pixel art, set **Project Settings → Rendering → Textures → Default Texture
Filter** to **Nearest**, so the art stays crisp.

## Walls and floors from a tileset (recommended for real levels)

Wall blocks are great for testing. For real planets, paint walls and floors with
tiles:

1. Make a tileset image (for example 32×32 tiles: floor, wall top, wall front).
2. Add a **TileMapLayer** named `Floor` directly under the room (above `Objects` in
   the scene tree). Create a TileSet with your image and paint the floor.
3. Add a second **TileMapLayer** named `Walls` **inside `Objects`**, and turn on its
   **Y Sort Enabled**. In the TileSet, add a **physics layer** and draw collision on
   the wall tiles, at the bottom part only (the footprint). Set each wall tile's
   **Y Sort Origin** to its bottom.
4. Paint walls. The player now walks behind and in front of them correctly.

When you have a tileset, you can delete the floor drawing (`floor_rect`) and the
wall blocks.

## Restyling the shop menu

Open `scenes/ui/shop_menu.tscn`. The panel, title, money text and Close button are
regular nodes you can restyle. Fonts, colors and sizes are under each node's
**Theme Overrides**. For a look shared across the whole game, create a **Theme**
resource and set it on the `Panel` node. Only the goods rows are built in code
(`shop_menu.gd → _make_row`).
