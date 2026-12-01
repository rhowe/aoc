let
  pkgs = import <nixpkgs> {};
  input = builtins.readFile (./input);
  inputlist = builtins.filter (e: builtins.isString e && e != "") (builtins.split "\n" input);
  listfreq = list: builtins.mapAttrs (name: value: builtins.length(value)) (builtins.groupBy (x: x) (list));
  attrValuesSorted = attrs: builtins.sort (x: y: builtins.lessThan y x) (builtins.attrValues attrs);

  inputfrequencies = listfreq inputlist;
  uniqueinputs = builtins.attrNames inputfrequencies;
  threshold = builtins.elemAt (attrValuesSorted (inputfrequencies)) 2;
  mostFrequentInputs = builtins.filter (e: (listfreq inputlist).${e} >= threshold) uniqueinputs;
in

builtins.foldl' builtins.mul 1 (map builtins.fromJSON mostFrequentInputs)
