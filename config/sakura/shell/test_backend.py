"""Isolated clipboard/focus/parser checks; never modify the desktop clipboard."""
from pathlib import Path
from tempfile import TemporaryDirectory
from unittest.mock import patch
import importlib.util, io, json, subprocess, unittest
from PIL import Image
spec=importlib.util.spec_from_file_location('sakura_backend',Path(__file__).with_name('backend.py'))
b=importlib.util.module_from_spec(spec);spec.loader.exec_module(b)

class BackendTests(unittest.TestCase):
 def setUp(self):
  self.temp=TemporaryDirectory(prefix='sakura-controls-test-');self.state=Path(self.temp.name)
  for folder in ['pins','thumbs']:(self.state/folder).mkdir()
  self.state_patch=patch.object(b,'STATE',self.state);self.state_patch.start()
  self.real_run=b.run;self.copied=None
  def isolated(args,data=None,timeout=6,binary=False):
   if args[0]=='cliphist':args=[args[0],'-db-path',str(self.state/'history.db'),*args[1:]]
   if args[0]=='wl-copy':self.copied=data;return b''
   return self.real_run(args,data,timeout,binary)
  self.run_patch=patch.object(b,'run',isolated);self.run_patch.start()
 def tearDown(self):self.run_patch.stop();self.state_patch.stop();self.temp.cleanup()
 def store(self,data):b.run(['cliphist','store'],data=data,binary=True)
 def test_text_pin_copy_and_unpin(self):
  payload='桜 — a multiline\nclipboard entry\n'.encode();self.store(payload)
  rows=b.clipboard()['entries'];self.assertEqual(len(rows),1)
  b.act('clipboard-pin',{'key':rows[0]['key']})
  pins=[x for x in b.clipboard()['entries'] if x['pinned']];self.assertEqual(len(pins),1)
  self.assertEqual(b.clip_data(pins[0]['key']),payload)
  self.assertTrue(b.act('clipboard-copy',{'key':pins[0]['key']})['copied']);self.assertEqual(self.copied,payload)
  b.act('clipboard-pin',{'key':pins[0]['key']});self.assertFalse(any(x['pinned'] for x in b.clipboard()['entries']))
 def test_image_preview_and_pin_roundtrip(self):
  image=Image.new('RGB',(120,70),'#F2A7B5');buffer=io.BytesIO();image.save(buffer,format='PNG');payload=buffer.getvalue();self.store(payload)
  row=b.clipboard()['entries'][0];self.assertEqual(row['kind'],'image');self.assertTrue(row['image'].endswith('.png'))
  b.act('clipboard-pin',{'key':row['key']});pin=next(x for x in b.clipboard()['entries'] if x['pinned'])
  self.assertEqual(b.clip_data(pin['key']),payload)
 def test_focus_pause_resume_and_reset(self):
  b.act('timer',{'action':'toggle'});self.assertTrue(b.timer_state()['running'])
  b.act('timer',{'action':'toggle'});self.assertFalse(b.timer_state()['running'])
  b.act('timer',{'action':'reset'});self.assertEqual(b.timer_state()['remaining'],1500)
 def test_nmcli_escaped_names(self):self.assertEqual(b.split_nm(r'yes:Example\: WiFi:88:WPA2'),['yes','Example: WiFi','88','WPA2'])
 def test_reject_unknown_actions_and_pin_paths(self):
  with self.assertRaises(ValueError):b.act('not-a-command',{})
  with self.assertRaises(ValueError):b.clip_data('pin:../../secret')

if __name__=='__main__':unittest.main()
