from pathlib import Path
import os
import plistlib
import re
from configure_mobile import read_env, ROOT
settings = read_env(ROOT / os.environ.get('MOBILE_ENV', '.env.mobile'))
root=Path(os.environ.get('IOS_BUILD','builds/ios'))
project=root/'PawHarbor.xcodeproj/project.pbxproj'
data=project.read_text()
team = settings.get('APPLE_TEAM_ID', '')
if team and not re.fullmatch(r'[A-Z0-9]{10}', team):
 raise SystemExit('APPLE_TEAM_ID must contain ten uppercase letters or digits')
data = data.replace('DEVELOPMENT_TEAM = LOCALDEBUG;', f'DEVELOPMENT_TEAM = "{team}";')
en='D0BCFE4518AEBDA2004A7AAE'
# Norwegian and Polish are copies of the English entry.
more={'nb':'AB1708AB0011AA3000000001','pl':'AB1708AB0011AA3000000002'}
assert data.count(en)==2
for line in data.splitlines():
 if en in line:
  localized='\n'.join(line.replace(en,key).replace('/* en */',f'/* {k} */').replace('en.lproj',f'{k}.lproj').replace('name = en;',f'name = {k};') for k,key in more.items())
  data=data.replace(line+'\n',line+'\n'+localized+'\n')
data=data.replace('knownRegions = (','knownRegions = (\n\t\t\t\tnb,\n\t\t\t\tpl,')
# The small native files for reminders, sign-in and the shop sit next to Godot's own source file.
assert data.count('dummy.cpp')==6,data.count('dummy.cpp')
for line in data.splitlines():
 if 'dummy.cpp' in line:
  more=''.join(line.replace('dummy.cpp',name).replace('sourcecode.cpp.cpp','sourcecode.c.objc').replace('1FF8DBB1',a).replace('1FF8DBB0',b)+'\n' for name,a,b in (('Reminders.m','1FF8DBC1','1FF8DBC0'),('Shelter.m','1FF8DBD1','1FF8DBD0'),('Ads.m','1FF8DBE1','1FF8DBE0')))
  data=data.replace(line+'\n',line+'\n'+more)
for name in ('Reminders.m','Shelter.m','Ads.m'):
 (root/'PawHarbor'/name).write_text(Path('mobile/ios',name).read_text())
# Google's films come as a Swift package. Xcode checks the fingerprint in the package itself.
data=data.replace("OTHER_LDFLAGS = \"","OTHER_LDFLAGS = \"-ObjC ")
PACK,PROD,BUILD='AB1708AB0011AA4000000001','AB1708AB0011AA4000000002','AB1708AB0011AA4000000003'
def once(pattern,text,what):
 global data
 data,n=re.subn(pattern,lambda m:m.group(0)+text,data,count=1,flags=re.S)
 assert n==1,what
once(r'/\* Begin PBXBuildFile section \*/\n',f'\t\t{BUILD} = {{isa = PBXBuildFile; productRef = {PROD}; }};\n','build files')
once(r'isa = PBXFrameworksBuildPhase;.*?files = \(\n',f'\t\t\t\t{BUILD},\n','frameworks')
once(r'isa = PBXNativeTarget;\n',f'\t\t\tpackageProductDependencies = ({PROD}, );\n','target')
once(r'isa = PBXProject;\n',f'\t\t\tpackageReferences = ({PACK}, );\n','project')
once(r'\tobjects = \{\n',f"""\t\t{PACK} = {{isa = XCRemoteSwiftPackageReference; repositoryURL = "https://github.com/googleads/swift-package-manager-google-mobile-ads.git"; requirement = {{kind = exactVersion; version = 13.13.0; }}; }};
\t\t{PROD} = {{isa = XCSwiftPackageProductDependency; package = {PACK}; productName = GoogleMobileAds; }};
""",'objects')
project.write_text(data)
entitlements=root/'PawHarbor/PawHarbor.entitlements'
ent=plistlib.loads(entitlements.read_bytes())
if settings.get('APPLE_SIGN_IN', 'false').lower() == 'true':
 ent['com.apple.developer.applesignin']=['Default']
entitlements.write_bytes(plistlib.dumps(ent))
# Godot writes empty reasons for camera, photos and microphone. The game asks for none of them and Apple refuses empty ones.
info=root/'PawHarbor/PawHarbor-Info.plist'
values=plistlib.loads(info.read_bytes())
for key in ('NSCameraUsageDescription','NSPhotoLibraryUsageDescription','NSMicrophoneUsageDescription'):
 if not values.get(key, '').strip():
  values.pop(key, None)
values['GADApplicationIdentifier']=settings.get('ADMOB_IOS_APP_ID') or 'ca-app-pub-3940256099942544~1458002511'
# Google's code does nothing at all before the player asks for a film.
values['GADDelayAppMeasurementInit']=True
values['SKAdNetworkItems']=[{'SKAdNetworkIdentifier':k} for k in Path('mobile/ios/skadnetworks.txt').read_text().split()]
# Apple wants a new build number for every upload. The version is the one in project.godot.
build=os.environ.get('BUILD_NUMBER', '')
if build:
 assert re.fullmatch(r'[0-9]{1,12}', build), build
 values['CFBundleVersion']=build
info.write_bytes(plistlib.dumps(values))
client=settings.get('GOOGLE_IOS_CLIENT_ID', '')
if client:
 tail='.apps.googleusercontent.com'
 if not client.endswith(tail):
  raise SystemExit('GOOGLE_IOS_CLIENT_ID must be an iOS OAuth client ID')
 info=root/'PawHarbor/PawHarbor-Info.plist'
 values=plistlib.loads(info.read_bytes())
 values.setdefault('CFBundleURLTypes', []).append({'CFBundleURLSchemes':['com.googleusercontent.apps.'+client[:-len(tail)]]})
 info.write_bytes(plistlib.dumps(values))
for locale,name in (('en','Paw Rescue'),('nb','Paw Rescue'),('pl','Paw Rescue')):
 folder=root/'PawHarbor'/(locale+'.lproj')
 folder.mkdir(exist_ok=True)
 (folder/'InfoPlist.strings').write_text(f'"CFBundleDisplayName" = "{name}";\n')
