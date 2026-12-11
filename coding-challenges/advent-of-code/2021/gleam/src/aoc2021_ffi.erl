-module(aoc2021_ffi).
-export([matches/2, tokens/2]).

matches(Text, Pattern) ->
    re:run(Text, <<"^(?:", Pattern/binary, ")$">>, [{capture, none}, unicode]) =:= match.

tokens(Text, Pattern) ->
    [Part || Part <- re:split(Text, Pattern, [{return, binary}, unicode]), Part =/= <<>>].
