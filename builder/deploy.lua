-- Load modules, get list of all required Lua files, copy them

--[[
  Author: Martin Eden
  Last mod.: 2026-11-28
]]

--[[
  How to use

  * Include root modules in <ModulesList>

  * Do one of

    * Copy this file to root Lua source directory

    * Call this file from Lua source directory:

        $ lua ../builder/deploy.lua

  Make sure that main Lua file executes without errors when
  loaded as module. If needed, make changes to it to behave so.
]]

--
local module_names = { 'generate_callgraphs_lua' }
--
package.path = package.path .. ';../../../?.lua'
--
local modules, deps
do
  arg[1] = '../samples/test.lua'
  arg[2] = '../output/'
  local observe_modules = require('workshop.system.observe_modules')
  modules, deps = observe_modules(module_names)
end
--
require('workshop.base')

local filelist
do
  local add_to = request('!.concepts.list.add_item')
  filelist = { }
  for _, module_rec in ipairs(modules) do
    add_to(filelist, module_rec[2])
  end
end

local deploy = request('!.mechs.deploy')

deploy(filelist)
--

--[=[ Depencencies observation block for meat
do
  local graph
  do
    local deps_to_graph = request('!.mechs.deps_to_graph')
    graph = deps_to_graph(deps)
  end
  -- [[ Export to .tgf
  do
    local output_file_name = '../deps/dependencies.tgf'
    local output
    do
      local output_file_class = request('!.concepts.streams.output.file')
      output = output_file_class.create(output_file_name)
    end
    local write_graph = request('!.concepts.coder_tgf.compile')
    output:open()
    write_graph(graph, output)
    output:close()
  end
  --]]
  -- [[ Export to .dot and to .svg
  do
    local output_file_name = '../deps/dependencies.dot'
    local output
    do
      local output_file_class = request('!.concepts.streams.output.file')
      output = output_file_class.create(output_file_name)
    end
    local write_graph = request('!.concepts.coder_graphviz.compile')
    output:open()
    write_graph(graph, output)
    output:close()

    local svg_file_name = '../deps/dependencies.svg'
    local get_cmd_dot_to_svg = request('!.mechs.cmdline.get_cmd_dot_to_svg')
    get_cmd_dot_to_svg(output_file_name, svg_file_name):execute()
  end
  --]]
end
--]=]

--[[
  202?
  2026 # # # # #
  2026-11-28
]]
