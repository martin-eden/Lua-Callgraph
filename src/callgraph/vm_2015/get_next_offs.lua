-- Return next possible instruction offsets for given instruction

--[[
  Author: Martin Eden
  Last mod.: 2026-09-04
]]

local terminators
local opcode_jmp
local basic_forks
local loopbacks
local opcode_forprep
do
  local flow_opcodes = request('flow_opcodes')
  local map_values = request('!.table.map_values')
  terminators = map_values(flow_opcodes[1])
  opcode_jmp = flow_opcodes[2]
  basic_forks = map_values(flow_opcodes[3])
  loopbacks = map_values(flow_opcodes[4])
  opcode_forprep = flow_opcodes[5]
end

local add_to_list = request('!.concepts.list.add_item')

-- Export:
return
  function(instruction)
    local next_offsets = { }

    local opcode = instruction[1]

    if terminators[opcode] then
      ;
    elseif (opcode == opcode_jmp) then
      add_to_list(next_offsets, tonumber(instruction[3]) + 1)
    elseif basic_forks[opcode] then
      add_to_list(next_offsets, 1)
      add_to_list(next_offsets, 2)
    elseif loopbacks[opcode] then
      add_to_list(next_offsets, tonumber(instruction[3]) + 1)
      add_to_list(next_offsets, 1)
    elseif (opcode == opcode_forprep) then
      add_to_list(next_offsets, tonumber(instruction[3]) + 1)
    else
      add_to_list(next_offsets, 1)
    end

    return next_offsets
  end

--[[
  2026 #
  2026-09-04
]]
