-- Generate needed names from source file and output dir names

--[[
  Author: Martin Eden
  Last mod.: 2026-11-28
]]

--[[
  Core storage format:

    1 [s] -- output directory
    2 [t] -- "padded index" which depends from number of items
]]

local pathname_from_str = request('!.concepts.path_name.pathname_from_str')
local pathname_to_str = request('!.concepts.path_name.pathname_to_str')
local list_to_str = request('!.concepts.list.to_string')

local get_output_dir =
  function(me)
    return pathname_to_str(me[1])
  end

local set_output_dir =
  function(me, output_dir_name)
    me[1] = pathname_from_str(output_dir_name)
  end

local set_num_items
do
  local padded_index_class = request('!.concepts.padded_index')
  set_num_items =
    function(me, num_items)
      me[2] = padded_index_class.create(num_items)
    end
end

local represent_index =
  function(me, index)
    return me[2]:to_string(index)
  end

local get_tgf_dir
local get_dot_dir
local get_svg_dir
local get_tgf_pathname
local get_dot_pathname
local get_dot_graphname
local get_svg_pathname
do
  local get_custom_name =
    function(me, name)
      return pathname_to_str({ get_output_dir(me), name })
    end

  local name_delimiter = request('!.concepts.ascii.chars').dot
  local format_tgf = 'tgf'
  local format_dot = 'dot'
  local format_svg = 'svg'
  local format_mmd = 'mmd'
  local listing_filename = 'listing.is'

  get_tgf_dir =
    function(me)
      return get_custom_name(me, format_tgf)
    end

  get_dot_dir =
    function(me)
      return get_custom_name(me, format_dot)
    end

  get_svg_dir =
    function(me)
      return get_custom_name(me, format_svg)
    end

  get_mmd_dir =
    function(me)
      return get_custom_name(me, format_mmd)
    end

  get_listing_pathname =
    function(me)
      return get_custom_name(me, listing_filename)
    end

  get_tgf_pathname =
    function(me, index)
      return
        pathname_to_str(
          {
            get_tgf_dir(me),
            list_to_str(
              { represent_index(me, index), format_tgf },
              name_delimiter
            ),
          }
        )
    end

  get_dot_pathname =
    function(me, index)
      return
        pathname_to_str(
          {
            get_dot_dir(me),
            list_to_str(
              { represent_index(me, index), format_dot },
              name_delimiter
            ),
          }
        )
    end

  get_svg_pathname =
    function(me, index)
      return
        pathname_to_str(
          {
            get_svg_dir(me),
            list_to_str(
              { represent_index(me, index), format_svg },
              name_delimiter
            ),
          }
        )
    end

  get_mmd_pathname =
    function(me, index)
      return
        pathname_to_str(
          {
            get_mmd_dir(me),
            list_to_str(
              { represent_index(me, index), format_mmd },
              name_delimiter
            ),
          }
        )
    end
end

local interface
do
  local create
  do
    local attach_methods = request('!.table.attach_methods')
    create =
      function()
        -- Allocate data slots. Data setup is done via methods
        local me = { [1] = false, [2] = false }
        attach_methods(me, interface)
        return interface
      end
  end

  interface =
    {
      create = create,

      set_output_dir = set_output_dir,
      set_num_items = set_num_items,

      get_output_dir = get_output_dir,
      get_tgf_dir = get_tgf_dir,
      get_dot_dir = get_dot_dir,
      get_svg_dir = get_svg_dir,
      get_mmd_dir = get_mmd_dir,

      get_listing_pathname = get_listing_pathname,
      get_tgf_pathname = get_tgf_pathname,
      get_dot_pathname = get_dot_pathname,
      get_svg_pathname = get_svg_pathname,
      get_mmd_pathname = get_mmd_pathname,
    }
end

-- Export:
return interface

--[[
  2026 # # # # # # #
  2026-11-28
]]
