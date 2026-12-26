#!/bin/sh
# Runs a package manager through Socket Firewall (sfw), like the shell aliases
# on the host. Installed in /opt/sfw/shims under each command's name; the
# directory is first on PATH, so scripts and non-interactive shells use it too
# (aliases would not reach them).
#
# sfw replaces HTTPS_PROXY for what it launches, so programs started through
# npx, `pnpm dlx` or `npm run` do not go through the credential gateway.
name=${0##*/}
self=/opt/sfw/shims

case "$name" in
  pn) tool=pnpm ;;
  pnx | pnpx) tool=pnpm; set -- dlx "$@" ;;
  *) tool=$name ;;
esac

# Find the real command: first match on PATH outside the shim directory. sfw is
# given its full path, so it can never call back into this shim.
real=
old_ifs=$IFS
IFS=:
for dir in $PATH; do
  [ "$dir" = "$self" ] && continue
  if [ -f "$dir/$tool" ] && [ -x "$dir/$tool" ]; then
    real=$dir/$tool
    break
  fi
done
IFS=$old_ifs

if [ -z "$real" ]; then
  echo "$tool: not installed in this container" >&2
  exit 127
fi
if [ ! -x /opt/sfw/sfw ]; then
  echo "Socket Firewall (sfw) is not installed, so '$name' was not run." >&2
  exit 127
fi
exec /opt/sfw/sfw "$real" "$@"
