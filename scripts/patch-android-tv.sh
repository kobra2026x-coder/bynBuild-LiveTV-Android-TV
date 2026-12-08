#!/usr/bin/env bash
set -euo pipefail
MANIFEST="android/app/src/main/AndroidManifest.xml"
RES="android/app/src/main/res/drawable-nodpi"
mkdir -p "$RES"
cp android-tv-banner.png "$RES/banner.png"
python3 - <<'PY'
import xml.etree.ElementTree as ET
p='android/app/src/main/AndroidManifest.xml'
ET.register_namespace('android','http://schemas.android.com/apk/res/android')
a='{http://schemas.android.com/apk/res/android}'
tree=ET.parse(p); root=tree.getroot()
# declare compatibility feature requirements for television devices
features=root.findall('uses-feature')
if not any(x.get(a+'name')=='android.software.leanback' for x in features):
    x=ET.Element('uses-feature');x.set(a+'name','android.software.leanback');x.set(a+'required','false')
    root.insert(0,x)
if not any(x.get(a+'name')=='android.hardware.touchscreen' for x in features):
    x=ET.Element('uses-feature');x.set(a+'name','android.hardware.touchscreen');x.set(a+'required','false')
    root.insert(0,x)
app=root.find('application')
if app is None: raise SystemExit('Android manifest has no application node')
app.set(a+'banner','@drawable/banner')
for activity in app.findall('activity'):
    if activity.get(a+'name','').endswith('MainActivity'):
        has_tv=False
        for f in activity.findall('intent-filter'):
            cats=[c.get(a+'name') for c in f.findall('category')]
            acts=[c.get(a+'name') for c in f.findall('action')]
            if 'android.intent.action.MAIN' in acts and 'android.intent.category.LEANBACK_LAUNCHER' in cats:
                has_tv=True
        if not has_tv:
            f=ET.SubElement(activity,'intent-filter')
            ET.SubElement(f,'action').set(a+'name','android.intent.action.MAIN')
            ET.SubElement(f,'category').set(a+'name','android.intent.category.LEANBACK_LAUNCHER')
tree.write(p,encoding='utf-8',xml_declaration=True)
PY
