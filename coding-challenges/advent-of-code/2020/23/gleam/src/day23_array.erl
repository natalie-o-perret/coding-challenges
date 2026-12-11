-module(day23_array).
-export([new/1, get/2, put/3]).
new(Size) -> atomics:new(Size, [{signed, false}]).
get(Array, Index) -> atomics:get(Array, Index).
put(Array, Index, Value) -> atomics:put(Array, Index, Value), nil.
