-- Parse string to map of words and intersect with another wordmap

--[[
  Author: Martin Eden
  Last mod.: 2026-11-28
]]

--[[
  Input
    1 [s] -- string with space-separated words
    2 [t] -- list of valid words
    3 [t] -- behavior
      explode_on_unknown [b] -- raise error on unknown words
      empty_means_all [b] -- return map of valid words
        when no known words found
  Output
    [t] -- map of words
]]

local get_words = request('!.concepts.words.from_string')
local map_values = request('!.table.map_values')
local subtract = request('!.table.subtract')
local intersect = request('!.table.intersect')
local is_empty = request('!.table.is_empty')

return
  function(wishes_str, valid_wishes, config)
    local empty_means_all = config.empty_means_all
    local explode_on_unknown = config.explode_on_unknown

    local wishmap
    do
      wishmap = map_values(get_words(wishes_str))

      local validmap = map_values(valid_wishes)

      if explode_on_unknown then
        local remnants = new(wishmap)
        subtract(remnants, validmap)

        if not is_empty(remnants) then
          error('Unknown token.')
        end
      end

      intersect(wishmap, validmap)

      if empty_means_all then
        if is_empty(wishmap) then
          wishmap = validmap
        end
      end
    end

    return wishmap
  end

--[[
  2026 #
]]
