#!/usr/bin/env python3
"""Render approved theme templates; never touch keybindings, icons or wallpaper ownership."""
from pathlib import Path
import argparse, colorsys, json, os, re, subprocess, tempfile
from PIL import Image,ImageStat
ROOT=Path.home()/'.config';BASE=ROOT/'sakura';STATE=BASE/'state';HERE=BASE/'moods'
FILES=['waybar/style.css','wofi/style.css','swaync/style.css','sakura/kitty.conf','alacritty/alacritty.toml','sakura/session/gtk-3.0/gtk.css','sakura/session/gtk-4.0/gtk.css','sakura/menus/gtk3.css','sakura/menus/gtk4.css','sakura/menus/qt6.qss','sakura/qt-colors.conf','hypr/hyprlock.conf','sakura/state/thunar.css']
SOURCE=dict(bg='#101014',surface='#1C1B22',raised='#28242D',text='#F4EAF0',muted='#A99BA5',pink='#F2A7B5',jade='#8CCBB5',gold='#D5B77A',border='#40353F',plum='#2B2230',warm='#28221E',side='#192A27')
THEMES={
 'jade-dusk':dict(bg='#101014',surface='#1C1B22',raised='#28242D',text='#F4EAF0',muted='#C8BAC6',pink='#F2A7B5',jade='#8CCBB5',gold='#D5B77A',border='#50424E',plum='#2B2230',warm='#28221E',side='#192A27',dark=True),
 'ink-night':dict(bg='#090A0F',surface='#13131C',raised='#22212D',text='#EFE3EC',muted='#C4B5C4',pink='#DA97B0',jade='#A8C3BB',gold='#C7B38B',border='#453C4D',plum='#201A2A',warm='#221F23',side='#182423',dark=True),
 'blossom-dawn':dict(bg='#F7EFF1',surface='#F3E6E9',raised='#E7D3DD',text='#30212C',muted='#6B4F61',pink='#9B3D5D',jade='#3C6659',gold='#876126',border='#BFA1AF',plum='#EDDAE4',warm='#EFE1D0',side='#DCE8DF',dark=False)
}

# Fixed RGB text keeps its light-mood ink after the background turns dark.
# Semantic ANSI roles let existing output follow later palette changes.
TEXT_ROLES={
 '89b4fa':'blue','f5c2e7':'magenta','a6e3a1':'green',
 '94e2d5':'cyan','89dceb':'brcyan','f9e2af':'yellow',
 'fab387':'bryellow','cba6f7':'brmagenta','f38ba8':'red',
 '6c7086':'brblack','cdd6f4':'normal','f2cdcd':'white','eba0ac':'brred',
}
DARK_TERMINAL_COLORS={
 'jade-dusk':[
  '#1C1B22','#F3ADBC','#ADDEC5','#EAD3A4','#B4CEF5','#F2B7D1','#ADE0D8','#E0D6DE',
  '#D0C2D0','#FFC0CC','#C3EBD8','#F7E2B9','#C8DEFF','#DAC1F4','#C7EFE8','#F4EAF0'
 ],
 'ink-night':[
  '#13131C','#ECB0C0','#B0D9C8','#DECAA7','#B8C9E9','#DDB4D5','#B2D8DB','#DED1DF',
  '#CCBECD','#F5C3CE','#CCE8DB','#F0DFBB','#D1DDF1','#D5C1EC','#D0ECEC','#EFE3EC'
 ],
}
DAWN_TERMINAL={
 'background':'#FAF4F4','foreground':'#18141D','background_opacity':'0.74',
 'selection_background':'#64203F','selection_foreground':'#FAF4F4',
 'cursor':'#64203F','cursor_text_color':'#FAF4F4','url_color':'#173A68',
 'tab_bar_background':'#FAF4F4','active_tab_foreground':'#64203F',
 'active_tab_background':'#E7D3DD','inactive_tab_foreground':'#44394D',
 'inactive_tab_background':'#FAF4F4',
 **dict(zip((f'color{i}' for i in range(16)),[
  '#18141D','#7B2034','#234831','#5A3F13','#173A68','#64203F','#174C46','#403648',
  '#493E51','#821A2D','#184731','#633A12','#193F70','#602A5B','#174955','#18141D'
 ])),
}

def rgb(c):return tuple(int(c[i:i+2],16) for i in (1,3,5))
def atomic(path,text):
 path.parent.mkdir(parents=True,exist_ok=True)
 mode=path.stat().st_mode&0o777 if path.exists() else 0o644
 tmp=path.with_name('.'+path.name+'.sakura-tmp');tmp.write_text(text);tmp.chmod(mode);tmp.replace(path)

def palette_theme(theme):return {k:theme[k] for k in ['bg','surface','raised','text','muted','pink','jade','gold','border','dark']}

def firefox_scheme(name,theme):
 # Protocol for the unmodified, Mozilla-signed CaelestiaFox theme bridge.
 # These fields cover browser chrome, menus, sidebars and the built-in new tab.
 colours={
  'background':theme['bg'],'onBackground':theme['text'],
  'surface':theme['bg'],'surfaceDim':theme['bg'],'surfaceBright':theme['raised'],
  'surfaceContainerLowest':theme['bg'],'surfaceContainerLow':theme['surface'],
  'surfaceContainer':theme['surface'],'surfaceContainerHigh':theme['raised'],
  'surfaceContainerHighest':theme['plum'],'surfaceVariant':theme['raised'],
  'onSurface':theme['text'],'onSurfaceVariant':theme['muted'],
  'outline':theme['muted'],'outlineVariant':theme['border'],
  'primary':theme['pink'],'onPrimary':theme['bg'],
  'primaryContainer':theme['plum'],'onPrimaryContainer':theme['text'],
  'secondary':theme['jade'],'onSecondary':theme['bg'],
  'secondaryContainer':theme['side'],'onSecondaryContainer':theme['text'],
  'tertiary':theme['gold'],'onTertiary':theme['bg'],
  'tertiaryContainer':theme['warm'],'onTertiaryContainer':theme['text'],
 }
 return {'name':'Sakura — '+name,'flavour':name,'variant':'sakura',
         'mode':'dark' if theme['dark'] else 'light',
         'colours':{key:value.removeprefix('#') for key,value in colours.items()}}

def write_firefox_assets(name,theme):
 atomic(STATE/'firefox-theme.json',json.dumps(firefox_scheme(name,theme))+'\n')

def render_terminal(text,theme):
 if theme['dark']:
  name=next(name for name,value in THEMES.items() if value==theme)
  colors=DARK_TERMINAL_COLORS[name]
  palette={f'color{i}':value for i,value in enumerate(colors)}
  palette.update(foreground=theme['text'],inactive_tab_foreground=colors[8])
 else:palette=DAWN_TERMINAL
 for key,value in palette.items():
  text=re.sub(r'(?m)^'+re.escape(key)+r'\s+[^\n]+',key+' '+value,text)
 return text

def write_terminal_assets(theme):
 # Preserve original preferences outside local Kitty. All three moods share
 # ANSI roles backed by their own contrasting terminal palettes.
 fish=(ROOT/'fish/conf.d/catppuccin_mocha.fish').read_text()
 fish=re.sub(r'(?i)(?<![0-9a-f])[0-9a-f]{6}(?![0-9a-f])',lambda m:TEXT_ROLES.get(m[0].lower(),m[0]),fish)
 fish=fish.replace('--background=585b70','--background='+('332F42' if theme['dark'] else 'E7D3DD'))
 fetch=(ROOT/'fastfetch/config.jsonc').read_text()
 def fetch_color(m):
  role=TEXT_ROLES.get(m[0][1:].lower())
  if role is None:return m[0]
  return 'default' if role=='normal' else ('light_'+role[2:] if role.startswith('br') else role)
 fetch=re.sub(r'#[0-9a-fA-F]{6}\b',fetch_color,fetch)
 atomic(STATE/'terminal-colors.fish','# Generated ANSI shell colors for the current mood.\n'+fish)
 atomic(STATE/'fastfetch-terminal.jsonc',fetch)
 # Keep cached Fish wrappers compatible until those terminals are reopened.
 atomic(STATE/'fastfetch-light.jsonc',fetch)
 # --config keeps btop in its existing TTY. Its normal preferences remain the base.
 config=(ROOT/'btop/btop.conf').read_text()
 for key,value in {'color_theme':'"blossom-dawn"','save_config_on_exit':'false'}.items():
  config=re.sub(r'(?m)^'+key+r'\s*=.*$',key+' = '+value,config)
 atomic(STATE/'btop-light.conf',config)
 for name in ['terminal-colors.fish','fastfetch-terminal.jsonc','fastfetch-light.jsonc','btop-light.conf']:
  (STATE/name).chmod(0o600)
 # Publish mode last so new shell commands only see complete assets.
 atomic(STATE/'terminal-mode',('dark' if theme['dark'] else 'light')+'\n')

def reload_terminals():
 # Signal Kitty itself; never send shell input or restart a running command.
 import signal
 try:
  clients=json.loads(subprocess.check_output(['hyprctl','-j','clients'],text=True,timeout=3))
  for pid in {c['pid'] for c in clients if c.get('class') in ('kitty','sakura-btop')}:
   try:os.kill(pid,signal.SIGUSR1)
   except ProcessLookupError:pass
 except (OSError,ValueError,subprocess.SubprocessError):pass

def wallpaper_luminance():
 try:
  x=json.loads(subprocess.check_output(['skwd-helm','current','--json'],text=True,timeout=3))
  outputs=x.get('outputs',[]) if isinstance(x,dict) else x
  for output in outputs:
   path=output.get('path') or output.get('current')
   if isinstance(path,dict):path=path.get('path')
   if path and Path(path).is_file():
    image=Image.open(path).convert('RGB');image=image.crop((0,0,image.width,max(1,image.height//14))).resize((96,8))
    return sum(ImageStat.Stat(image).mean)/765
 except Exception:pass
 return 0.5

def transform(text,theme):
 mapping={v.upper():theme[k] for k,v in SOURCE.items()}
 mapping.update({'#202E29':theme['side'],'#51434F':theme['border'],'#7E707B':theme['muted'],'#C8BAC6':theme['muted'],'#1D3029':theme['side'],'#30291F':theme['warm'],'#302331':theme['plum'],'#24332E':theme['side'],'#181419':theme['bg'],'#241D24':theme['raised'],'#35252E':theme['plum'],'#C8AFBD':theme['muted'],'#60434E':theme['border'],'#202F2B':theme['side'],'#3E514A':theme['border'],'#253A33':theme['side'],'#8B7C88':theme['muted'],'#6D5F6B':theme['muted'],'#C9E4D9':theme['jade']})
 # Surfaces represented as RGB literals must change along with hex colors.
 rgbmap={rgb(k):rgb(v) for k,v in mapping.items()}
 for old,key in [((30,22,32),'plum'),((32,27,23),'warm'),((18,31,28),'side'),((39,27,40),'plum'),((39,32,27),'warm'),((22,39,35),'side'),((24,20,25),'bg'),((36,29,36),'raised'),((37,30,42),'plum'),((21,36,31),'side'),((31,23,35),'plum'),((29,48,41),'side'),((48,41,31),'warm'),((43,39,31),'warm'),((48,35,49),'plum'),((36,51,46),'side')]:rgbmap[old]=rgb(theme[key])
 def replace_hex(m):
  token=m[0];base=token[:7].upper()
  if len(token)==9 and ('#'+token[3:].upper()) in mapping:return token[:3]+mapping['#'+token[3:].upper()][1:]
  if base in mapping:return mapping[base]+token[7:]
  if not theme['dark']:
   color=rgb(base);h,l,s=colorsys.rgb_to_hls(*(c/255 for c in color))
   if l>0.62:
    values=colorsys.hls_to_rgb(h,0.36,s)
    return '#'+''.join(f'{round(c*255):02X}' for c in values)+token[7:]
  return token
 text=re.sub(r'#[0-9a-fA-F]{8}\b|#[0-9a-fA-F]{6}\b',replace_hex,text)
 def replace_rgb(m):
  a=tuple(int(m[i]) for i in (2,3,4));b=rgbmap.get(a,a)
  return m[1]+'('+', '.join(map(str,b))+(m[5] or '')+')'
 text=re.sub(r'\b(rgba?|RGBA?)\(\s*(\d+)\s*,\s*(\d+)\s*,\s*(\d+)(\s*,\s*[\d.]+)?\s*\)',replace_rgb,text)
 # SwayNC's comma-separated channels and Qt palette RGB triplets.
 for old,new in sorted(rgbmap.items()):
  text=re.sub(r'(?<![\d,])'+r'\s*,\s*'.join(map(str,old))+r'(?!\s*,\s*\d)',', '.join(map(str,new)),text)
 # Hyprlock stores colors without a leading hash.
 for old,new in mapping.items():text=re.sub(r'(?i)(?<=\()'+old[1:]+r'(?=[0-9a-f]{0,2}\))',new[1:],text)
 return text

def validate_css(rendered):
 groups={'3.0':['waybar/style.css','wofi/style.css','sakura/session/gtk-3.0/gtk.css','sakura/menus/gtk3.css','sakura/state/thunar.css'],'4.0':['swaync/style.css','sakura/session/gtk-4.0/gtk.css','sakura/menus/gtk4.css']}
 with tempfile.TemporaryDirectory(prefix='sakura-mood-') as directory:
  for version,files in groups.items():
   paths=[]
   for name in files:
    path=Path(directory)/name;path.parent.mkdir(parents=True,exist_ok=True);path.write_text(rendered[name]);paths.append(str(path))
   code="import gi,sys;gi.require_version('Gtk',sys.argv[1]);from gi.repository import Gtk\nfor p in sys.argv[2:]:\n c=Gtk.CssProvider();errors=[];c.connect('parsing-error',lambda _,s,e:errors.append(str(e)));c.load_from_path(p)\n if errors:raise RuntimeError('; '.join(errors))"
   subprocess.run(['python3','-c',code,version,*paths],check=True,capture_output=True)

def apply(name,refresh=False):
 theme=THEMES[name];rendered={p:transform((HERE/'templates'/p).read_text(),theme) for p in FILES}
 rendered['sakura/kitty.conf']=render_terminal(rendered['sakura/kitty.conf'],theme)
 luminance=wallpaper_luminance()
 # A light wallpaper raises the dark panel opacity instead of washing out labels.
 opacity=(0.88 if not theme['dark'] else (max(0.66,min(0.82,0.60+luminance*0.24)) if name=='jade-dusk' else max(0.76,min(0.88,0.70+luminance*0.20))))
 rendered['waybar/style.css']=re.sub(r'(\.modules-(?:left|center|right) \{ background: rgba\([^;]+, )0\.66(\);)',lambda m:m[1]+f'{opacity:.2f}'+m[2],rendered['waybar/style.css'])
 validate_css(rendered)
 if refresh:
  atomic(ROOT/'waybar/style.css',rendered['waybar/style.css']);atomic(BASE/'waybar.css',rendered['waybar/style.css'])
  subprocess.run(['pkill','-USR2','-u',str(os.getuid()),'-x','waybar'],check=False)
  return {'name':name,'bar_opacity':round(opacity,2),'wallpaper_luminance':round(luminance,3)}
 for path,text in rendered.items():atomic(ROOT/path,text)
 write_terminal_assets(theme)
 for source,dest in [('waybar/style.css','sakura/waybar.css'),('wofi/style.css','sakura/wofi.css'),('swaync/style.css','sakura/swaync.css'),('hypr/hyprlock.conf','sakura/hyprlock.conf')]:atomic(ROOT/dest,rendered[source])
 override='-- Generated only by Sakura desktop moods.\nhl.config({general={col={active_border={colors={"'+theme['pink']+'","'+theme['jade']+'","'+theme['gold']+'"},angle=35},inactive_border="'+theme['border']+'"}}})\n'
 atomic(HERE/'current.lua',override)
 atomic(STATE/'theme.json',json.dumps(palette_theme(theme))+'\n')
 settings=json.loads((STATE/'settings.json').read_text());settings['mood']=name;atomic(STATE/'settings.json',json.dumps(settings)+'\n')
 write_firefox_assets(name,theme)
 reload_terminals()
 if not refresh:
  subprocess.run(['hyprctl','reload'],check=True,capture_output=True)
  subprocess.run(['pkill','-USR2','-u',str(os.getuid()),'-x','waybar'],check=False)
  subprocess.run(['swaync-client','-rs'],check=True,capture_output=True)
 else:
  subprocess.run(['pkill','-USR2','-u',str(os.getuid()),'-x','waybar'],check=False)
 return {'name':name,'bar_opacity':round(opacity,2),'wallpaper_luminance':round(luminance,3)}

if __name__=='__main__':
 parser=argparse.ArgumentParser();parser.add_argument('command',choices=['apply','refresh']);parser.add_argument('name',choices=list(THEMES),nargs='?');args=parser.parse_args()
 name=args.name or json.loads((STATE/'settings.json').read_text()).get('mood','jade-dusk')
 print(json.dumps(apply(name,args.command=='refresh')))
