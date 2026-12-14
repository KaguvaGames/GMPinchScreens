"""Puts back into GMPinchScreens.yy what extgen's output lacks (run by tools/mac/extgen.sh; twice does no harm):
the iOS frameworks and the text of the local network question, Android's permissions, and the HTML5 file."""
import json, pathlib, re, subprocess, sys, uuid
ROOT = pathlib.Path(__file__).resolve().parents[1]
F = ROOT / 'source/GMPinchScreens_gml/extensions/GMPinchScreens/GMPinchScreens.yy'
d = json.loads(re.sub(r',(\s*[}\]])', r'\1', F.read_text(encoding='utf-8')))


def framework(n):
    return {"$GMExtensionFrameworkEntry": "", "%Name": n, "embed": 0, "name": n, "resourceType": "GMExtensionFrameworkEntry", "resourceVersion": "2.0",
            "weakReference": False}


def option(name, kind, value, title, text):
    return {"$GMExtensionOption": "", "%Name": name, "defaultValue": value, "description": text, "displayName": title, "exportToINI": False, "extensionId": None,
            "guid": str(uuid.uuid5(uuid.NAMESPACE_URL, 'gmpinchscreens-option-' + name)), "hidden": False, "listItems": [], "name": name, "optType": kind,
            "resourceType": "GMExtensionOption", "resourceVersion": "2.0"}


d['androidPermissions'] = ['android.permission.INTERNET', 'android.permission.ACCESS_NETWORK_STATE', 'android.permission.ACCESS_WIFI_STATE',
                           'android.permission.CHANGE_WIFI_MULTICAST_STATE']
d['androidcodeinjection'] = ''
d['iosSystemFrameworkEntries'] = [framework(n + '.framework') for n in ('Foundation', 'UIKit')]
d['iosThirdPartyFrameworkEntries'] = [framework('GMPinchScreens.xcframework')]
d['options'] = [
    option('ios_network', 0, 'True', 'iOS: add the local network text', 'Adds NSLocalNetworkUsageDescription to Info.plist: the words iOS shows when the game first looks for '
           'other devices. Turn it off when another extension already adds it, or when the game only uses PinchScreensNetwork.Game.'),
    option('ios_network_text', 2, 'The game finds the other phones on the table, to make one big screen.', 'iOS: local network text', 'Why the game looks for other devices')]
d['ioscodeinjection'] = ("\r\n<YYIosPlist>\r\n<toExpand condition='${YYEXTOPT_GMPinchScreens_ios_network}'>\r\n<key>NSLocalNetworkUsageDescription</key>\r\n"
                         "<string>${YYEXTOPT_GMPinchScreens_ios_network_text}</string>\r\n</toExpand>\r\n</YYIosPlist>\r\n")
F.write_text(json.dumps(d, indent=2, ensure_ascii=False) + '\n', encoding='utf-8', newline='\n')
subprocess.check_call([sys.executable, str(ROOT / 'tools/web/make_web.py'), '--yy'])
print('GMPinchScreens.yy: frameworks, options, HTML5 file;', len(d['files'][0]['functions']), 'functions')
