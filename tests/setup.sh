#!/bin/bash
# Checks Set up and unsetup on a throwaway config with a stand-in hyprctl; the
# real config is never touched. Usage: tests/setup.sh
plugin=$(cd "$(dirname "$0")/.." && pwd)
dir=$(mktemp -d) || exit 1
trap 'rm -rf -- "$dir"' EXIT
mkdir -p "$dir/bin" "$dir/config/hypr" "$dir/plugin"
cp "$plugin/extended-keybindings-viewer" "$dir/plugin/"
echo 'loaded = true' >"$dir/plugin/bindings.lua"
export PATH="$dir/bin:$PATH" XDG_CONFIG_HOME="$dir/config"
file=$dir/config/hypr/bindings.lua helper=$dir/plugin/extended-keybindings-viewer
# "Loaded" is whether the config file runs bindings.lua.
cat >"$dir/bin/hyprctl" <<END
#!/bin/bash
[[ \$1 == binds ]] || exit 0
if [[ \$(lua -e 'dofile("$file") print(loaded)' 2>/dev/null) == true ]]; then
  echo '[{"submap":"io.github.erikrjohansson.extended-keybindings-viewer"}]'
else echo '[]'; fi
END
printf '#!/bin/bash\n' >"$dir/bin/omarchy-shell"
chmod +x "$dir"/bin/*
check() { [[ $2 == "$3" ]] || { printf 'FAIL %s\n  got:  %q\n  want: %q\n' "$1" "$2" "$3"; exit 1; }; }
all() { cat "$file"; printf x; }

original=$'-- mine\nmine = 1\n\n'
printf '%s' "$original" >"$file"
check "set up" "$("$helper" setup 2>&1)" setup
check "set up is seen" "$("$helper" status)" setup
mv "$dir/plugin/bindings.lua" "$dir/gone"
check "the config still loads without the plugin" "$(lua -e "dofile('$file') print(mine)" 2>&1)" 1
mv "$dir/gone" "$dir/plugin/bindings.lua"
check "unsetup" "$("$helper" unsetup 2>&1)" not-setup
check "unsetup leaves the rest as it was" "$(all)" "${original}x"

# The block versions before 0.5.1 wrote, with and without a final newline.
begin=$(sed -n 's/^block_begin="\(.*\)"$/\1/p' "$helper") end=$(sed -n 's/^block_end="\(.*\)"$/\1/p' "$helper")
old="$begin"$'\n'"dofile(\"$dir/plugin/bindings.lua\")"$'\n'"$end"
for tail in $'\n' "" $'\nafter = 1\n'; do
  printf '%s' "$original$old$tail" >"$file"
  check "old block is seen" "$("$helper" status)" setup
  check "old block is removed" "$("$helper" unsetup 2>&1)" not-setup
  check "old block leaves the rest" "$(all)" "$original${tail#$'\n'}x"
done
# Hyprland takes a command starting with [ for window rules and runs nothing.
command=$(lua -e "
  hl = setmetatable({}, { __index = function() return function() return {} end end })
  o = { bind = function(keys, _, command) if keys == 'SUPER + K' then print(command) end end }
  dofile('$plugin/bindings.lua')" 2>&1)
check "SUPER + K runs a command" "$([[ $command == *"shell summon"* && $command != "["* ]] && echo yes)" yes
echo "setup: PASS"
