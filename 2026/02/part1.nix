let
  pkgs = import <nixpkgs> {};
  input = builtins.readFile (./input);
  inputchars = builtins.map (x: builtins.elemAt x 0) (builtins.filter (e: builtins.isList e && e != ["\n"]) (builtins.split "(.)" input));
  waypointIndexes = {
    r = 0;
    o = 1;
	 y = 2;
	 g = 3;
	 b = 4;
	 v = 5;
  };
  waypoints = builtins.map (ch: waypointIndexes.${ch}) inputchars;
  dist = start: end: let d = if end == start then 6 else end - start;
  in if d < 0 then d+6 else d;
in
builtins.foldl'
  (acc: elem: {pos = elem; distance = (acc.distance + (dist acc.pos elem));})
  {pos = 0; distance = 0;}
  waypoints
