let
  # Input parsing
  input = builtins.readFile (./input);
  rows = builtins.filter (e: builtins.isString e && e != "") (builtins.split "\n" input);

  width = builtins.stringLength (builtins.elemAt rows 0);
  height = builtins.length rows;
  possibleSquareSizes = builtins.filter (x: x != 0) (range (min width height));

  splitchars = str: builtins.map (x: builtins.elemAt x 0) (builtins.filter (e: builtins.isList e) (builtins.split "(.)" str));
  grid = builtins.map splitchars rows;
  min = a: b: if a < b then a else b;
  maxDimension = min width height;

  isTree = forest: x: y: (builtins.elemAt (builtins.elemAt forest x) y) == "#";
  isSquare = forest: x: y: width:
    x - width >= 0
	 && y - width >= 0
    && (isTree forest x y)
    && (isTree forest x (y - width))
    && (isTree forest (x - width) y)
    && (isTree forest (x - width) (y - width))
  ;

  isGridSquare = x: y: width: isSquare grid x y width;
  squareCount = x: y:
    let
	   maxSquare = min x y;
	   steps = builtins.filter (x: x <= maxSquare) possibleSquareSizes;
	 in
    builtins.length (builtins.filter (size: isGridSquare x y size) steps)
  ;

  range = x: let
    rangeHelper = x: acc:
	   if x == 0
		then acc ++ [0]
	   else rangeHelper (x - 1) (acc ++ [x]);
	 in
	 rangeHelper x [];

  squareCounts = coordinates:
    builtins.foldl' (total: coord: total + (squareCount (builtins.elemAt coord 0) (builtins.elemAt coord 1))) 0 coordinates
  ;

  pairList = list: value:
    builtins.map (elem: [elem value]) list
  ;

  cartesianProduct = list1: list2:
    let
	   product = builtins.map (elem: (pairList list2 elem)) list1;
	 in
    builtins.foldl' (acc: elem: acc ++ elem) [] product
  ;

  columnIds = range (width - 1);
  rowIds = range (height - 1);
in

squareCounts (cartesianProduct columnIds rowIds)
