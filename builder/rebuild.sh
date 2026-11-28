#!/bin/sh

# Pack program into one executable Lua code file

#
# Author: Martin Eden
# Last mod.: 2026-11-28
#

#
# Result is placed in "deploy/"
#
# Toolchain uses my "lua code melder" tool to combine files into one:
#
#   https://github.com/martin-eden/lua_code_melder
#
# Toolchain uses my "lua code formatter" tool to strip comments:
#
#   https://github.com/martin-eden/lua_code_formatter
#

set -e -u

#
# src/
#

cd ../src

# ( Get dependencies from [workshop]
rm -r -f workshop/

lua ../builder/deploy.lua

mv deploy/workshop/ .
rm -r deploy/
# )

#
# builder/
#

cd ../builder

# ( Combine all Lua code, reformat and strip comments
./meld ../src/ generate_callgraphs_lua ../deploy/generate_callgraphs_lua.melded.lua

./reformat_lua \
  ../deploy/generate_callgraphs_lua.melded.lua \
  ../deploy/generate_callgraphs_lua.melded.stripped.lua \
  --~keep-comments \
  --right-margin=72
rm ../deploy/generate_callgraphs_lua.melded.lua
# )

#
# deploy/
#

cd ../deploy

# Add shebang
echo '#!/usr/local/bin/lua'"\n" > generate_callgraphs_lua.melded.stripped.shebanged.lua
cat generate_callgraphs_lua.melded.stripped.lua >> generate_callgraphs_lua.melded.stripped.shebanged.lua
rm generate_callgraphs_lua.melded.stripped.lua

# Final rename
mv \
  generate_callgraphs_lua.melded.stripped.shebanged.lua \
  generate_callgraphs_lua

# Make executable
chmod +x generate_callgraphs_lua

# Do test run
./generate_callgraphs_lua ../samples/test.lua ../output

# 2026 # # # # #
# 2026-11-28
