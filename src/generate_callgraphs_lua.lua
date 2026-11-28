-- Create callgraphs for Lua VM instructions

--[[
  Author: Martin Eden
  Last mod.: 2026-11-28
]]

require('workshop.base')

local space
local newline
do
  local ascii = request('!.concepts.ascii.chars')
  space = ascii.space
  newline = ascii.newline
end

local export_listing
do
  local out_file_class = request('!.concepts.streams.output.file')
  local get_bytecode_listing = request('!.programs.get_bytecode_listing')
  export_listing =
    function(sourcecode_pathname, listing_pathname)
      local out_file = out_file_class.create(listing_pathname)
      out_file:open()
      get_bytecode_listing({ sourcecode_pathname }, out_file)
      out_file:close()
    end
end

local load_listing
do
  local in_file_class = request('!.concepts.streams.input.file')
  local parse_itness = request('!.concepts.codec_itness.parse')
  load_listing =
    function(listing_pathname)
      local result
      local in_file = in_file_class.create(listing_pathname)
      in_file:open()
      result = parse_itness(in_file)
      in_file:close()
      return result
    end
end

--[[
  Create callgraph for given parsed closure listing

  Sample input:

    {
      [1] = 'TEST 9 0',
      [2] = 'JMP 3',
      [3] = 'GETUPVAL 10 6',
    }

  Sample output:

    {
      [1] = { [1] = 'TEST 9 0', [2] = 'JMP 3', [3] = 'GETUPVAL 10 6' },
      [2] = { [1] = { 2, 3 }, [2] = { 6 }, [3] = { 4 } },
    }
]]
local get_callgraph
do
  local words_to_str = request('!.concepts.words.to_string')
  local get_next_ones = request('callgraph.get_next_ones')
  local add_to_list = request('!.concepts.list.add_item')
  get_callgraph =
    function(closure)
      local labels = { }
      local links = { }

      for index, instruction in ipairs(closure) do
        labels[index] = words_to_str(instruction)
        links[index] = get_next_ones(index, instruction)
      end

      return { labels, links }
    end
end

local export_to_tgf
local export_to_dot
local export_to_mmd
do
  local out_file_class = request('!.concepts.streams.output.file')
  do
    local callgraph_to_tgf = request('!.concepts.coder_tgf.compile')
    export_to_tgf =
      function(callgraph, file_name)
        local out_file = out_file_class.create(file_name)
        out_file:open()
        callgraph_to_tgf(callgraph, out_file)
        out_file:close()
      end
  end
  do
    local callgraph_to_dot = request('!.concepts.coder_graphviz.compile')
    export_to_dot =
      function(callgraph, file_name)
        local out_file = out_file_class.create(file_name)
        out_file:open()
        callgraph_to_dot(callgraph, out_file)
        out_file:close()
      end
  end
  do
    local callgraph_to_mmd = request('!.concepts.coder_mmd.compile')
    export_to_mmd =
      function(callgraph, file_name)
        local out_file = out_file_class.create(file_name)
        out_file:open()
        callgraph_to_mmd(callgraph, out_file)
        out_file:close()
      end
  end
end

local dot_to_svg
do
  local get_cmd_dot_to_svg =
    request('!.mechs.cmdline.get_cmd_dot_to_svg')
  dot_to_svg =
    function(dot_pathname, svg_pathname)
      local command = get_cmd_dot_to_svg(dot_pathname, svg_pathname)
      local is_ok, result = command:execute()
      if not is_ok then
        error(result.error)
      end
    end
end

local words_to_str = request('!.concepts.words.to_string')

local valid_wishes = { 'tgf', 'dot', 'svg', 'mmd' }

local usage_text =
[[
Creates VM instruction call graphs for Lua code

Usage: <lua_file_name> <output_dir> [<wishes>]

Careful, we will recreate <output_dir>!

<wishes> is a string with space-separated words of what to export
  You have to quote it for shell.
  Possible wishes: ]] ..
  words_to_str(valid_wishes) ..
[[

  If <wishes> is empty we will process all possible wishes.

-- Martin, 2026-11
]]

local console_write =
  function(str)
    io.stdout:write(str)
  end

local console_print =
  function(str)
    console_write(str)
    console_write(newline)
  end

local names_giver = request('names_giver').create()
local get_wishes = request('get_wishes')

-- Main
do
  local sourcecode_pathname = arg[1]
  local output_dir_name = arg[2]
  local wishes_str = arg[3] or ''

  if not (sourcecode_pathname and output_dir_name) then
    console_write(usage_text)
    return
  end

  console_print('( Generating callgraphs')

  names_giver:set_output_dir(output_dir_name)

  local wishes =
    get_wishes(
      wishes_str,
      valid_wishes,
      {
        empty_means_all = true,
        explode_on_unknown = true,
      }
    )

  local action_export_tgf
  local action_export_dot
  local action_export_svg
  local action_export_mmd
  do
    action_export_tgf = wishes.tgf
    action_export_dot = wishes.dot or wishes.svg
    action_export_svg = wishes.svg
    action_export_mmd = wishes.mmd
  end

  do
    local recreate_dir = request('!.file_system.directory.recreate')
    recreate_dir(names_giver:get_output_dir())
    if action_export_tgf then
      recreate_dir(names_giver:get_tgf_dir())
    end
    if action_export_dot then
      recreate_dir(names_giver:get_dot_dir())
    end
    if action_export_svg then
      recreate_dir(names_giver:get_svg_dir())
    end
    if action_export_mmd then
      recreate_dir(names_giver:get_mmd_dir())
    end
  end

  local chunks
  do
    local listing_pathname = names_giver:get_listing_pathname()
    export_listing(sourcecode_pathname, listing_pathname)
    chunks = load_listing(listing_pathname)
  end

  names_giver:set_num_items(#chunks)

  for chunk_index, chunk in ipairs(chunks) do
    local callgraph = get_callgraph(chunk)
    if action_export_tgf then
      export_to_tgf(callgraph, names_giver:get_tgf_pathname(chunk_index))
    end
    if action_export_dot then
      export_to_dot(callgraph, names_giver:get_dot_pathname(chunk_index))
      if action_export_svg then
        dot_to_svg(
          names_giver:get_dot_pathname(chunk_index),
          names_giver:get_svg_pathname(chunk_index)
        )
      end
    end
    if action_export_mmd then
      export_to_mmd(callgraph, names_giver:get_mmd_pathname(chunk_index))
    end
  end

  do
    local remove_dir = request('!.file_system.directory.remove')
    if not wishes.dot then
      remove_dir(names_giver:get_dot_dir())
    end

    local remove_file = request('!.file_system.file.remove')
    remove_file(names_giver:get_listing_pathname())
  end

  console_print(')')
end

--[[
  2026 # # # # # # # #
  2026-09-22
]]
