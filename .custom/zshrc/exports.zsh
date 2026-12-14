# Exports
# - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

# snap
for snap_dir in /snap/bin /var/lib/snapd/snap/bin; do
  case ":$PATH:" in
    *":$snap_dir:"*) ;;
    *) export PATH="$PATH:$snap_dir" ;;
  esac
done
# snap end

# pnpm
export PNPM_HOME="$HOME/.local/share/pnpm"
case ":$PATH:" in
  *":$PNPM_HOME/bin:"*) ;;
  *) export PATH="$PNPM_HOME/bin:$PNPM_HOME:$PATH" ;;
esac
# pnpm end

# bin
case ":$PATH:" in
  *":$HOME/.local/bin:"*) ;;
  *) export PATH="$HOME/.local/bin:$PATH" ;;
esac
# bin end

# nvm
export NVM_DIR="$HOME/.nvm"
[[ -s /usr/share/nvm/nvm.sh ]] && source /usr/share/nvm/nvm.sh
# nvm end

# starship
export STARSHIP_CONFIG=~/.custom/configs/starship.toml
# starship end

# snappy-switcher
export SNAPPY_BINARY="/usr/bin/snappy-switcher"
# snappy-switcher end

# android sdk manager
export ANDROID_HOME=/opt/android-sdk
case ":$PATH:" in
  *":$ANDROID_HOME/cmdline-tools/latest/bin:"*) ;;
  *) export PATH="$PATH:$ANDROID_HOME/cmdline-tools/latest/bin" ;;
esac
# android sdk manager end

# - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
