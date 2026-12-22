set -eu
mkdir -p work/installer outputs
pkgbuild --compression legacy --min-os-version 14.0 --root work/prod --component-plist installer/components.plist --identifier local.murmur.dictation.pkg --version 1.4.1 --install-location /Applications work/installer/Core.pkg
productbuild --synthesize --package work/installer/Core.pkg work/install.xml
python3 - <<'PY'
p='work/install.xml'
s=open(p).read()
i=s.index('>',s.index('<installer-gui-script'))+1
s=s[:i]+'''
    <title>Murmur 1.4.1</title>
    <welcome file="Welcome.html"/>
    <conclusion file="Finish.html"/>
'''+s[i:]
import re
s=re.sub(r' hostArchitectures="[^"]+"','',s).replace('<options ','<options hostArchitectures="arm64" ')
open(p,'w').write(s)
PY
productbuild --distribution work/install.xml --resources installer/assets --package-path work/installer outputs/Murmur-1.4.1.pkg
