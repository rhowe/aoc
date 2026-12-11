let
  # Input parsing
  filter = builtins.filter;
  map = builtins.map;
  input = builtins.readFile (./input);
  rows = filter (e: builtins.isString e && e != "") (builtins.split "\n" input);

  gridWidth = builtins.stringLength (builtins.elemAt rows 0);
  gridHeight = builtins.length rows;

  # All possible coordinates in the grid
  gridCoords = builtins.foldl' (acc: elem: acc ++ elem) [] (map (y: builtins.map (x: [x y]) (range gridWidth)) (range gridHeight));

  splitchars = str: map (x: builtins.elemAt x 0) (filter (e: builtins.isList e) (builtins.split "(.)" str));
  grid = map splitchars rows;

  isTree = forest: x: y: (builtins.elemAt (builtins.elemAt forest x) y) == "#";

  range = size: builtins.genList (x: x) size;

  coord2x = coord: builtins.elemAt coord 0;
  coord2y = coord: builtins.elemAt coord 1;

  isGridTree = coord: let
    coordX = coord2x coord;
	 coordY = coord2y coord;
  in
  coordX >= 0
  && coordX < gridWidth
  && coordY >= 0
  && coordY < gridHeight
  && isTree grid coordX coordY;

  treeCoords = filter isGridTree gridCoords;

  bottomLeftCorners = tree: trees:
    let
	   treeX = coord2x tree;
		treeY = coord2y tree;
	   possibilities = filter (coord: ((coord2x coord) < treeX) && (coord2y coord) <= treeY) gridCoords;
	 in
    filter isGridTree possibilities
  ;

  countSquares = tree: trees:
  let
    bottomLefts = bottomLeftCorners tree trees;
	 isSq = bottomRight: bottomLeft:
    let
	   bottomRightX = coord2x bottomRight;
	   bottomRightY = coord2y bottomRight;
		bottomLeftX = coord2x bottomLeft;
		bottomLeftY = coord2y bottomLeft;
	   sizeX = bottomRightX - bottomLeftX;
	   sizeY = bottomRightY - bottomLeftY;
		topRight = [(bottomRightX + sizeY) ((coord2y bottomRight) - sizeX)];
		topLeft = [(bottomLeftX + sizeY) ((coord2y bottomLeft) - sizeX)];
		in
	   (isGridTree topRight) && (isGridTree topLeft)
	 ;
  in
    builtins.length (filter (bottomLeft: isSq tree bottomLeft) bottomLefts)
  ;
in
builtins.foldl' (total: tree: total + (countSquares tree treeCoords)) 0 treeCoords
