#!/usr/bin/env bash
# Short notes for ssh-flavoured trace events.

# tt_ssh_kind <event>: connect, auth, channel or empty.
tt_ssh_kind() {
  local event=$1
  case "$event" in
    *ssh.connect*|*ssh.handshake*) printf 'connect' ;;
    *ssh.auth*|*ssh.key*) printf 'auth' ;;
    *ssh.channel*|*ssh.forward*) printf 'channel' ;;
    *) printf '' ;;
  esac
}

# tt_ssh_alias <message>: first known alias mentioned in the text.
tt_ssh_alias() {
  local msg=$1 alias
  for alias in bastion edge buildbox jump; do
    case "$msg" in
      *"$alias"*) printf '%s' "$alias"; return 0 ;;
    esac
  done
  return 0
}

# tt_ssh_note <line>: compact note such as "auth edge".
tt_ssh_note() {
  local line=$1 event msg kind alias
  event=$(tt_field "$line" event)
  msg=$(tt_field "$line" msg)
  [ -n "$msg" ] || msg=$(tt_field "$line" message)
  kind=$(tt_ssh_kind "$event")
  [ -n "$kind" ] || return 0
  alias=$(tt_ssh_alias "$msg")
  if [ -n "$alias" ]; then
    printf '%s %s' "$kind" "$alias"
  else
    printf '%s' "$kind"
  fi
}
