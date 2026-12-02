#!/usr/bin/env python3
"""Local JSON-lines bridge. Commands are argument arrays, never shell strings."""
from pathlib import Path
from concurrent.futures import ThreadPoolExecutor
from datetime import datetime
import base64, hashlib, io, json, math, os, re, subprocess, sys, threading, time, urllib.parse, urllib.request

ROOT = Path.home()/'.config'
BASE = ROOT/'sakura'
STATE = BASE/'state'
STATE.mkdir(exist_ok=True, mode=0o700)
for folder in ['thumbs','pins']:
    (STATE/folder).mkdir(exist_ok=True, mode=0o700)
lock = threading.RLock()
output_lock = threading.Lock()
weather_lock = threading.Lock()
last_wallpaper = None
profile_cache = {}
DEFAULT_THEME = dict(bg='#101014', surface='#211E28', raised='#302A36', text='#F4EAF0', muted='#C8BAC6', pink='#F2A7B5', jade='#8CCBB5', gold='#D5B77A', border='#50424E', dark=True)

def run(args, data=None, timeout=6, binary=False):
    result=subprocess.run(args,input=data,capture_output=True,text=not binary,timeout=timeout,env={**os.environ,'LC_ALL':'C'})
    if result.returncode:
        message=result.stderr if not binary else result.stderr.decode(errors='replace')
        raise RuntimeError(message.strip()[:240] or f'{args[0]} could not complete the request')
    return result.stdout

def read_json(path, default):
    try:return json.loads(path.read_text())
    except (OSError,ValueError):return default

def write_json(path, data):
    temp=path.with_suffix('.tmp')
    temp.write_text(json.dumps(data,ensure_ascii=False)+'\n');temp.chmod(0o600);temp.replace(path)

def settings():return read_json(STATE/'settings.json',{'city':'Rajahmundry','mood':'jade-dusk'})
def config():return {'settings':settings(),'theme':read_json(STATE/'theme.json',DEFAULT_THEME)}

def volume(target):
    raw=run(['wpctl','get-volume',target]);m=re.search(r'Volume:\s*([\d.]+)',raw)
    return {'value':round(float(m[1])*100) if m else 0,'muted':'MUTED' in raw}

def brightness():
    values=run(['brightnessctl','-m']).strip().split(',')
    return int(values[3].rstrip('%'))

def battery():
    for p in Path('/sys/class/power_supply').glob('BAT*'):
        def val(name, default='0'):
            try:return (p/name).read_text().strip()
            except OSError:return default
        capacity=int(val('capacity'));status=val('status','Unknown');hours=0
        energy=float(val('energy_now'));power=float(val('power_now'))
        if power>0:
            hours=(max(0,float(val('energy_full'))-energy) if status=='Charging' else energy)/power
        return {'value':capacity,'status':status,'estimate':(f'{int(hours)}h {round(hours%1*60):02d}m' if hours>0 else '')}
    return {'value':0,'status':'No battery','estimate':''}

def timer_state():
    with lock:return timer_state_locked()

def timer_state_locked():
    x=read_json(STATE/'focus.json',{'remaining':1500,'running':False,'total':1500})
    if x.get('running'):
        x['remaining']=max(0,math.ceil(x.get('deadline',time.time())-time.time()))
        if x['remaining']==0:
            x['running']=False;write_json(STATE/'focus.json',x)
            detached(['notify-send','-a','Sanctuary','-i','appointment-soon','Focus complete','Take a short break.'])
    return x

def status():
    data={'battery':battery(),'timer':timer_state()}
    for name,fn in [('audio',lambda:volume('@DEFAULT_AUDIO_SINK@')),('mic',lambda:volume('@DEFAULT_AUDIO_SOURCE@')),('brightness',brightness)]:
        try:data[name]=fn()
        except Exception:data[name]={'value':0,'muted':False} if name!='brightness' else 0
    return data

def fetch_json(url):
    request=urllib.request.Request(url,headers={'User-Agent':'Sakura-Sanctuary/1.0'})
    with urllib.request.urlopen(request,timeout=10) as result:return json.load(result)

def weather(force=False):
    with weather_lock:return weather_locked(force)

def weather_locked(force=False):
    city=settings().get('city','Rajahmundry')
    cached=read_json(STATE/'weather.json',{})
    if cached.get('city')==city and time.time()-cached.get('fetched',0)<1800 and not force:return cached
    try:
        location=read_json(STATE/'location.json',{})
        if location.get('query')!=city:
            results=fetch_json('https://geocoding-api.open-meteo.com/v1/search?'+urllib.parse.urlencode({'name':city,'count':5,'language':'en','format':'json'})).get('results',[])
            if not results:raise ValueError('City not found. Try adding the country.')
            place=next((x for x in results if x.get('country_code')=='IN'),results[0]) if city.lower()=='rajahmundry' else results[0]
            location={'query':city,'latitude':place['latitude'],'longitude':place['longitude'],'name':place['name'],'country':place.get('country','')}
            write_json(STATE/'location.json',location)
        query={'latitude':location['latitude'],'longitude':location['longitude'],'current':'temperature_2m,apparent_temperature,weather_code,relative_humidity_2m','daily':'temperature_2m_max,temperature_2m_min','forecast_days':1,'timezone':'auto'}
        result=fetch_json('https://api.open-meteo.com/v1/forecast?'+urllib.parse.urlencode(query))
        current=result['current'];code=current['weather_code']
        description=('Clear sky' if code==0 else 'Partly cloudy' if code<3 else 'Overcast' if code==3 else 'Fog' if code<50 else 'Drizzle' if code<60 else 'Rain' if code<70 else 'Snow' if code<80 else 'Rain showers' if code<90 else 'Thunderstorms')
        data={'city':city,'place':location['name'],'country':location['country'],'temperature':round(current['temperature_2m']),'feels':round(current['apparent_temperature']),'humidity':current['relative_humidity_2m'],'description':description,'code':code,'high':round(result['daily']['temperature_2m_max'][0]),'low':round(result['daily']['temperature_2m_min'][0]),'fetched':time.time(),'stale':False,'source':'Open-Meteo'}
        write_json(STATE/'weather.json',data);return data
    except Exception:
        if cached.get('city')==city:return {**cached,'stale':True}
        return {'city':city,'error':'Weather unavailable. Try Refresh when connected.','stale':True,'source':'Open-Meteo'}

def split_nm(line):return [x.replace('\\:',':').replace('\\\\','\\') for x in re.split(r'(?<!\\):',line)]

def networks():
    enabled=run(['nmcli','radio','wifi']).strip()=='enabled'
    profiles=[]
    for line in run(['nmcli','-t','-f','UUID,NAME,TYPE','connection','show']).splitlines():
        parts=split_nm(line)
        if len(parts)==3 and parts[2]=='802-11-wireless':
            token,name,_=parts
            cached=profile_cache.get(token)
            if cached is None or time.time()-cached[0]>300:
                try:ssid=run(['nmcli','-g','802-11-wireless.ssid','connection','show','uuid',token]).strip()
                except Exception:ssid=name
                profile_cache[token]=(time.time(),ssid)
            profiles.append({'uuid':token,'name':name,'ssid':profile_cache[token][1]})
    rows={}
    if enabled:
        for line in run(['nmcli','-t','-f','ACTIVE,SSID,SIGNAL,SECURITY','device','wifi','list','--rescan','no']).splitlines():
            parts=split_nm(line)
            if len(parts)<4 or not parts[1]:continue
            active,ssid,signal,security=parts[:4]
            if ssid in rows and rows[ssid]['active']:continue
            if ssid in rows and active!='yes' and int(signal or 0)<=rows[ssid]['signal']:continue
            profile=next((p for p in profiles if p.get('ssid',p['name'])==ssid),None)
            rows[ssid]={'ssid':ssid,'active':active=='yes','signal':int(signal or 0),'security':security or 'Open','uuid':profile['uuid'] if profile else ''}
    return {'enabled':enabled,'networks':sorted(rows.values(),key=lambda x:(not x['active'],-x['signal']))[:18],'profiles':profiles}

def bluetooth():
    try:raw=run(['bluetoothctl','show'])
    except Exception:return {'available':False,'enabled':False,'devices':[]}
    rows=[]
    for line in run(['bluetoothctl','devices']).splitlines()[:16]:
        m=re.match(r'Device ([0-9A-Fa-f:]{17}) (.*)',line)
        if not m:continue
        info=run(['bluetoothctl','info',m[1]],timeout=3)
        if 'Paired: yes' not in info and 'Connected: yes' not in info:continue
        rows.append({'address':m[1],'name':m[2],'connected':'Connected: yes' in info,'paired':'Paired: yes' in info})
    return {'available':True,'enabled':'Powered: yes' in raw,'devices':rows}

def audio():
    nodes=json.loads(run(['pw-dump']))
    def default_id(target):
        m=re.search(r'^id\s+(\d+)',run(['wpctl','inspect',target]));return int(m[1]) if m else -1
    sink=default_id('@DEFAULT_AUDIO_SINK@');source=default_id('@DEFAULT_AUDIO_SOURCE@')
    devices=[]
    for node in nodes:
        props=node.get('info',{}).get('props',{})
        category=props.get('media.class')
        if category not in ['Audio/Sink','Audio/Source']:continue
        devices.append({'id':node['id'],'name':props.get('node.description',props.get('node.name','Audio device')),'kind':'output' if category=='Audio/Sink' else 'input','active':node['id']==(sink if category=='Audio/Sink' else source)})
    return {**status(),'devices':devices}

def history_lines():
    result={}
    for line in run(['cliphist','list'],timeout=8).splitlines()[:100]:
        parts=line.split('\t',1)
        if len(parts)==2 and parts[0].isdigit():result[parts[0]]=line
    return result

def clip_data(key):
    if key.startswith('pin:'):
        token=key[4:]
        if not re.fullmatch(r'[a-f0-9]{64}',token):raise ValueError('Invalid pin')
        return (STATE/'pins'/f'{token}.bin').read_bytes()
    if not key.startswith('history:'):raise ValueError('Invalid clipboard entry')
    token=key[8:];line=history_lines().get(token)
    if line is None:raise ValueError('That clipboard entry is no longer available')
    return run(['cliphist','decode'],data=line.encode(),binary=True)

def image_preview(data, token):
    from PIL import Image
    image=Image.open(io.BytesIO(data));image.thumbnail((320,180))
    path=STATE/'thumbs'/f'{token}.png';image.save(path);path.chmod(0o600)
    return path.as_uri()

def clipboard():
    pins=read_json(STATE/'pins.json',[]);entries=[]
    for p in pins:
        if (STATE/'pins'/f'{p["token"]}.bin').exists():entries.append({**p,'key':'pin:'+p['token'],'pinned':True})
    image_count=0
    for token,line in history_lines().items():
        preview=line.split('\t',1)[1];is_image='[[ binary data' in preview and re.search(r'\b(png|jpg|jpeg|bmp|webp)\b',preview,re.I) is not None
        row={'key':'history:'+token,'text':preview[:500],'image':'','pinned':False,'kind':'image' if is_image else 'text'}
        if is_image and image_count<16:
            try:row['image']=image_preview(clip_data(row['key']),'history-'+token);image_count+=1
            except Exception:pass
        entries.append(row)
    # Thumbnails are disposable; pinned originals are retained separately.
    keep={Path(urllib.parse.urlparse(e.get('image','')).path).name for e in entries if e.get('image')}
    for p in (STATE/'thumbs').glob('*.png'):
        if p.name not in keep:p.unlink(missing_ok=True)
    return {'entries':entries}

def detached(args):
    subprocess.Popen(args,stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL,start_new_session=True)

def act(name,data):
    with lock:
        if name=='volume':
            value=max(0,min(100,int(data.get('value',0))));target='@DEFAULT_AUDIO_SOURCE@' if data.get('mic') else '@DEFAULT_AUDIO_SINK@'
            run(['wpctl','set-volume','-l','1',target,str(value/100)])
        elif name=='mute':run(['wpctl','set-mute','@DEFAULT_AUDIO_SOURCE@' if data.get('mic') else '@DEFAULT_AUDIO_SINK@','toggle'])
        elif name=='brightness':run(['brightnessctl','set',str(max(5,min(100,int(data['value']))))+'%'])
        elif name=='audio-default':
            device=int(data['id']);assert any(d['id']==device for d in audio()['devices']);run(['wpctl','set-default',str(device)])
        elif name=='wifi':run(['nmcli','radio','wifi','on' if data['enabled'] else 'off'])
        elif name=='network-connect':
            token=str(data['uuid']);assert any(p['uuid']==token for p in networks()['profiles']);run(['nmcli','--wait','15','connection','up','uuid',token],timeout=18)
        elif name=='network-editor':detached([str(BASE/'bin/run'),'nm-connection-editor'])
        elif name=='bluetooth-power':run(['bluetoothctl','power','on' if data['enabled'] else 'off'])
        elif name=='bluetooth-connect':
            address=str(data['address']);assert re.fullmatch(r'[0-9A-Fa-f:]{17}',address)
            run(['bluetoothctl','--timeout','12','connect' if data['connect'] else 'disconnect',address],timeout=15)
        elif name=='bluetooth-editor':detached([str(BASE/'bin/run'),'blueman-manager'])
        elif name=='clipboard-copy':
            payload=clip_data(str(data['key']));args=['wl-copy']
            if payload.startswith(b'\x89PNG'):args+=['--type','image/png']
            elif payload.startswith(b'\xff\xd8'):args+=['--type','image/jpeg']
            run(args,data=payload,binary=True)
            return {'copied':True,'message':'Copied to clipboard'}
        elif name=='clipboard-pin':
            key=str(data['key']);pins=read_json(STATE/'pins.json',[])
            if key.startswith('pin:'):
                token=key[4:];pins=[p for p in pins if p['token']!=token]
                write_json(STATE/'pins.json',pins);(STATE/'pins'/f'{token}.bin').unlink(missing_ok=True)
            else:
                payload=clip_data(key)
                if len(payload)>32*1024*1024:raise ValueError('This item is too large to pin')
                token=hashlib.sha256(payload).hexdigest();dest=STATE/'pins'/f'{token}.bin';dest.write_bytes(payload);dest.chmod(0o600)
                text=payload.decode(errors='replace')[:500];image='';kind='text'
                try:image=image_preview(payload,'pin-'+token);kind='image';text='Pinned image'
                except Exception:pass
                pins=[p for p in pins if p['token']!=token]+[{'token':token,'text':text,'image':image,'kind':kind}]
                write_json(STATE/'pins.json',pins)
        elif name=='city':
            city=str(data['city']).strip()[:100]
            if len(city)<2:raise ValueError('Enter a city name')
            x=settings();x['city']=city;write_json(STATE/'settings.json',x)
        elif name=='timer':
            x=timer_state();action=data.get('action')
            if action=='reset':x={'remaining':1500,'running':False,'total':1500}
            elif action=='toggle':
                if x.get('running'):x['running']=False
                else:
                    if not x.get('remaining'):x['remaining']=x.get('total',1500)
                    x['running']=True;x['deadline']=time.time()+x['remaining']
            write_json(STATE/'focus.json',x)
        elif name=='mood':
            value=str(data['name']);assert value in ['blossom-dawn','jade-dusk','ink-night']
            run(['python3',str(BASE/'moods/mood.py'),'apply',value],timeout=25)
        elif name=='apps':detached([str(BASE/'bin/launch')])
        elif name=='wallpaper':detached([str(BASE/'bin/wallpaper')])
        else:raise ValueError('Unknown action')
    return {'message':''}

def contrast():
    global last_wallpaper
    try:
        state=json.loads(run(['skwd-helm','current','--json'],timeout=3))
        outputs=state.get('outputs',[]) if isinstance(state,dict) else state
        fingerprint=json.dumps([{k:x.get(k) for k in ['name','path','current','key']} for x in outputs],sort_keys=True)
        if last_wallpaper is None:
            last_wallpaper=fingerprint;return {'changed':False}
        if fingerprint!=last_wallpaper:
            last_wallpaper=fingerprint
            with lock:run(['python3',str(BASE/'moods/mood.py'),'refresh'],timeout=15)
            return {'changed':True}
    except Exception:pass
    return {'changed':False}

def request(msg):
    kind=msg.get('type');data=msg.get('data',{})
    functions={'contrast':contrast,'config':config,'status':status,'weather':lambda:weather(data.get('force',False)),'network':networks,'bluetooth':bluetooth,'audio':audio,'clipboard':clipboard,'action':lambda:act(data['name'],data.get('args',{}))}
    try:
        if kind not in functions:raise ValueError('Unknown request')
        response={'type':kind,'id':msg.get('id',0),'data':functions[kind]()}
    except Exception as exc:response={'type':kind,'id':msg.get('id',0),'error':str(exc)[:240]}
    with output_lock:print(json.dumps(response,ensure_ascii=False),flush=True)

if __name__=='__main__':
    if len(sys.argv)>1:
        request({'type':sys.argv[1],'data':json.loads(sys.argv[2]) if len(sys.argv)>2 else {}})
    else:
        with ThreadPoolExecutor(max_workers=4) as pool:
            for line in sys.stdin:
                try:
                    msg=json.loads(line)
                    if isinstance(msg,dict):pool.submit(request,msg)
                except ValueError:pass
