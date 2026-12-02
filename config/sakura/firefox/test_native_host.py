"""Native-message framing, atomic mood updates and disconnect regression checks."""
from pathlib import Path
import importlib.util
import json
import os
import select
import struct
import subprocess
import sys
import tempfile
import unittest

HOST = Path(__file__).with_name('native_host.py')
spec = importlib.util.spec_from_file_location('sakura_firefox_host', HOST)
host = importlib.util.module_from_spec(spec)
spec.loader.exec_module(host)


class NativeHostTests(unittest.TestCase):
    def setUp(self):
        self.directory = tempfile.TemporaryDirectory(prefix='sakura-firefox-host-')
        self.state = Path(self.directory.name) / 'firefox-theme.json'
        self.payload = {'name': 'Sakura', 'flavour': 'jade-dusk', 'mode': 'dark',
                        'colours': {'surface': '101014', 'onSurface': 'F4EAF0'}}
        self.write(self.payload)
        code = "from pathlib import Path; import runpy,sys; runpy.run_path(sys.argv[1],run_name='native_host_test')['serve'](Path(sys.argv[2]))"
        self.process = subprocess.Popen([sys.executable, '-c', code, str(HOST), str(self.state)],
                                        stdin=subprocess.PIPE, stdout=subprocess.PIPE,
                                        stderr=subprocess.PIPE, bufsize=0)

    def tearDown(self):
        if self.process.stdin and not self.process.stdin.closed:
            self.process.stdin.close()
        try:
            self.process.wait(timeout=2)
        except subprocess.TimeoutExpired:
            self.process.kill()
            self.process.wait(timeout=2)
        self.process.stdout.close()
        self.process.stderr.close()
        self.directory.cleanup()

    def write(self, payload):
        temporary = self.state.with_suffix('.new')
        temporary.write_text(json.dumps(payload))
        temporary.replace(self.state)

    def message(self):
        def read_exact(size):
            data = b''
            while len(data) < size:
                self.assertTrue(select.select([self.process.stdout], [], [], 2)[0],
                                'native host did not send a complete frame')
                chunk = os.read(self.process.stdout.fileno(), size - len(data))
                self.assertTrue(chunk, 'native host closed an incomplete frame')
                data += chunk
            return data
        size, = struct.unpack('=I', read_exact(4))
        self.assertLess(size, host.MAX_PAYLOAD)
        return json.loads(read_exact(size))

    def test_initial_state_and_all_three_atomic_moods(self):
        self.assertEqual(self.message(), self.payload)
        for name, mode, background in [('blossom-dawn', 'light', 'F7EFF1'),
                                        ('ink-night', 'dark', '090A0F'),
                                        ('jade-dusk', 'dark', '101014')]:
            payload = dict(self.payload, flavour=name, mode=mode,
                           colours={'surface': background, 'onSurface': '30212C'})
            self.write(payload)
            self.assertEqual(self.message(), payload)

    def test_duplicate_and_invalid_updates_keep_last_theme(self):
        self.message()
        self.write(self.payload)
        self.assertFalse(select.select([self.process.stdout], [], [], .15)[0])
        self.write(dict(self.payload, colours={'surface': 'not-css'}))
        self.assertFalse(select.select([self.process.stdout], [], [], .15)[0])
        good = dict(self.payload, flavour='ink-night')
        self.write(good)
        self.assertEqual(self.message(), good)

    def test_browser_disconnect_exits_without_orphan(self):
        self.message()
        self.process.stdin.close()
        self.assertEqual(self.process.wait(timeout=2), 0)


if __name__ == '__main__':
    unittest.main()
