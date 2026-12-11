-module(recipe_array).
-export([new/0, get/2, set/3, delete/1]).

% Chunked storage grows without moving existing elements.
new() -> ets:new(?MODULE, [set, private]).
get(Array, Index) ->
    [{_, Chunk}] = ets:lookup(Array, Index div 65536),
    atomics:get(Chunk, Index rem 65536 + 1).
set(Array, Index, Value) ->
    Key = Index div 65536,
    Chunk = case ets:lookup(Array, Key) of
        [{_, Existing}] -> Existing;
        [] -> New = atomics:new(65536, [{signed, false}]),
              ets:insert(Array, {Key, New}), New
    end,
    atomics:put(Chunk, Index rem 65536 + 1, Value),
    nil.
delete(Array) -> ets:delete(Array), nil.
