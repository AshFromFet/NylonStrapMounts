# Pipe strap mounts

[pipe_strap_mount.scad](pipe_strap_mount.scad) makes three mounts for 25 NB pipe (33.7 mm OD by default). Each strap wraps under a pipe and pulls it upward against a bonded friction liner. The load rests on a deck with rounded ends and radiused side edges. The locks and reinforcing screws sit below the deck.

![Mounted bodies and side cutaways showing the loaded strand in orange, the return tail in green and the brake liner in red](pipe_mount_threading.png)

| OpenSCAD `mount_style` | Load face | Default geometry |
| --- | --- | --- |
| `single` | Flat | One pipe, one pipe lock and an opposite double-back anchor |
| `bridge` | Flat | Two parallel pipes on 150 mm centres, one lock per pipe |
| `cradle` | Concave circular arc | Two pipes on 150 mm centres, a 120 mm diameter round load |

Set `pipe_od` to the measured tube diameter and `pipe_spacing` to the **centre-to-centre** distance. The two-pipe styles cover 50–400 mm centres with the default tube. Set `load_diameter` for the cradle. Each lane takes a separate length of webbing. Set `webbing_width`, `webbing_thickness` and `parallel_straps` to suit the straps.

## Assembly and threading

1. Bond a rubber strip or a flexible printed liner to the concave shoe above each pipe, one per strap lane. The default 2 mm liner for 25 mm webbing can be cut from sheet about 30 mm around the curve by 26.6 mm along the pipe. The `brake` view exports the matching curved liner when dimensions change.
2. Slide the pipe ends through the closed cheeks. Open the `threading` view for a cutaway of the first lane. Drape the middle of one strap over the load. Take an end over the rounded deck lip, down the outside of the pipe, under it and up the inboard side.
3. Pass the end over the brake shoe and around the round locking bar. Bring it back under the bar, up through the gap between bar and shoe, and back over the shoe **under the first pass**. Follow the first pass back under the pipe, keeping the tail against the pipe. Bring it up over the deck lip where you can pull it. The loaded strand pinches the return at the nose of the shoe.
4. On a bridge or cradle, repeat at the other pipe with the other end of the same strap. On the single mount, take that end down around the outside of the opposite nose, under both bars, up around the far bar and back down through the gap. Tuck it between the nose and the first pass and bring it back up to the deck edge. Feed slack through the turns and pull the tails to snug the load.

Each pipe has two **6 mm radial screw guides at each axial end**, accessible from underneath. The guide length through the printed wall defaults to 10 mm and adjusts from 5 to 15 mm with `screw_depth`. The guides open into the pipe bore so reinforcing screws can engage the tube. Holding force and screw capacity require physical testing with the intended tube, liner and webbing.

## Build

```sh
python build.py --list
python build.py pipe_mount1_25.stl pipe_bridge2_50.stl pipe_cradle2_25.stl
python build.py pipe_brake_25.stl
```

[build.py](build.py) includes 25 and 50 mm webbing with one through five parallel lanes for each style. In `pipe_cradle2_25.stl`, the first number counts straps and the second gives webbing width in millimetres. The one-lane 25 mm targets ending in `_50cc` and `_400cc` use those pipe spacings. The corresponding cradle presets fit 60 and 300 mm diameter loads.

For other dimensions, use the OpenSCAD Customizer and export with `view="print"`. The body stands on an end cheek with the pipe axes vertical. Check slicer support under the upper cheeks and dividers. Use `mounted` to inspect the load face and `brake` to export a liner for printing in flexible material.
