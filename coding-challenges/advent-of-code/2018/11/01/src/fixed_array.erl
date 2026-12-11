-module(fixed_array).
-export([new/1, get/2, set/3]).

new(Size) -> atomics:new(Size, [{signed, true}]).
get(Array, Index) -> atomics:get(Array, Index + 1).
set(Array, Index, Value) -> atomics:put(Array, Index + 1, Value), nil.
