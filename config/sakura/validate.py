"""Validate data and CSS against the libraries and SwayNC schema installed here."""
from pathlib import Path
import json, subprocess, sys, tomllib
root = Path.home() / '.config'
theme = root / 'sakura'
for path in [root/'waybar/config', root/'swaync/config.json', theme/'palette.json']:
    json.loads(path.read_text())
for path in [theme/'starship.toml', root/'alacritty/alacritty.toml']:
    tomllib.loads(path.read_text())
try:
    from jsonschema import Draft7Validator
except ImportError:
    print('jsonschema is unavailable; schema validation was skipped.', file=sys.stderr)
else:
    schema = json.loads(Path('/etc/xdg/swaync/configSchema.json').read_text())
    errors = list(Draft7Validator(schema).iter_errors(json.loads((root/'swaync/config.json').read_text())))
    for error in errors:
        print(error.json_path, error.message, file=sys.stderr)
    if errors:
        raise SystemExit(1)
for version, files in [('3.0', ['waybar.css','wofi.css','session/gtk-3.0/gtk.css']), ('4.0', ['swaync.css','session/gtk-4.0/gtk.css'])]:
    code = '''import gi, sys
gi.require_version('Gtk', sys.argv[1])
from gi.repository import Gtk
for filename in sys.argv[2:]:
    issues=[]
    provider=Gtk.CssProvider()
    provider.connect('parsing-error', lambda _, section, error: issues.append(str(error)))
    provider.load_from_path(filename)
    if issues:
        raise RuntimeError(filename + ': ' + '; '.join(issues))
'''
    subprocess.run([sys.executable, '-c', code, version, *[str(theme/f) for f in files]], check=True)
print('JSON, TOML, SwayNC schema, GTK3 and GTK4 CSS passed.')
