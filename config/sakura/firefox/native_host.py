#!/usr/bin/env python3
"""Push only Sakura mood colors to the signed Firefox theme bridge."""
from pathlib import Path
import ctypes
import json
import os
import selectors
import struct
import sys

STATE = Path.home() / '.config/sakura/state/firefox-theme.json'
MAX_PAYLOAD = 64 * 1024


def read_theme(path):
    payload = path.read_bytes()
    if len(payload) > MAX_PAYLOAD:
        raise ValueError('Theme file is too large')
    data = json.loads(payload)
    if data.get('flavour') not in ('jade-dusk', 'ink-night', 'blossom-dawn'):
        raise ValueError('Unknown mood')
    if data.get('mode') not in ('dark', 'light'):
        raise ValueError('Invalid color scheme')
    colours = data.get('colours', {})
    if not colours or any(not isinstance(c, str) or len(c) != 6 or
                          any(ch not in '0123456789abcdefABCDEF' for ch in c)
                          for c in colours.values()):
        raise ValueError('Invalid theme colors')
    return json.dumps(data, separators=(',', ':')).encode()


def serve(path=STATE):
    libc = ctypes.CDLL(None, use_errno=True)
    libc.inotify_init1.argtypes = [ctypes.c_int]
    libc.inotify_add_watch.argtypes = [ctypes.c_int, ctypes.c_char_p, ctypes.c_uint32]
    fd = libc.inotify_init1(os.O_CLOEXEC | os.O_NONBLOCK)
    if fd < 0:
        raise OSError(ctypes.get_errno(), 'Cannot watch mood state')
    try:
        if libc.inotify_add_watch(fd, os.fsencode(path.parent), 0x8 | 0x80 | 0x100) < 0:
            raise OSError(ctypes.get_errno(), 'Cannot watch mood directory')
        previous = None

        def publish():
            nonlocal previous
            try:
                payload = read_theme(path)
            except (OSError, ValueError, TypeError):
                # Retain the last valid browser theme if an update is incomplete.
                return
            if payload != previous:
                sys.stdout.buffer.write(struct.pack('=I', len(payload)) + payload)
                sys.stdout.buffer.flush()
                previous = payload

        with selectors.DefaultSelector() as events:
            events.register(fd, selectors.EVENT_READ, 'mood')
            events.register(sys.stdin.fileno(), selectors.EVENT_READ, 'browser')
            publish()
            while True:
                for key, _ in events.select():
                    if key.data == 'browser':
                        # No commands are accepted. EOF means Firefox disconnected.
                        if not os.read(sys.stdin.fileno(), 4096):
                            return
                    else:
                        data = os.read(fd, 65536)
                        offset = 0
                        changed = False
                        while offset + 16 <= len(data):
                            _, _, _, size = struct.unpack_from('iIII', data, offset)
                            name = data[offset + 16:offset + 16 + size].split(b'\0', 1)[0]
                            changed |= name == os.fsencode(path.name)
                            offset += 16 + size
                        if changed:
                            publish()
    finally:
        os.close(fd)


if __name__ == '__main__':
    try:
        serve()
    except (BrokenPipeError, KeyboardInterrupt):
        pass
    except Exception as error:
        print('Sakura Firefox bridge:', error, file=sys.stderr)
        sys.exit(1)
