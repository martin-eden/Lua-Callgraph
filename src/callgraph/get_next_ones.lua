-- Core function to determine next instructions

--[[
  Author: Martin Eden
  Last mod.: 2026-11-28
]]

local get_next_offs
do
  local get_next_offs_2015 = request('vm_2015.get_next_offs')
  local get_next_offs_2020 = request('vm_2020.get_next_offs')

  local is_lua_53 = (_VERSION == 'Lua 5.3')
  local is_lua_54 = (_VERSION == 'Lua 5.4')
  local is_lua_55 = (_VERSION == 'Lua 5.5')

  if is_lua_53 then
    get_next_offs = get_next_offs_2015
  elseif is_lua_54 or is_lua_55 then
    get_next_offs = get_next_offs_2020
  end
end

local add_to_list = request('!.concepts.list.add_item')

-- Export:
return
  function(instruction_index, instruction)
    local next_offs = get_next_offs(instruction)
    local next_ones = { }
    for _, offs in ipairs(next_offs) do
      add_to_list(next_ones, instruction_index + offs)
    end
    return next_ones
  end

--[[
  2026 # # #
  2026-09-04
]]
