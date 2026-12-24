import sys

smali, hexstr = sys.argv[1], sys.argv[2]
s = open(smali).read()
old = 'const-string p1, "CONFIG_CUSTOM_PLATFORM_SIGNATURE"'
if old not in s:
    sys.stderr.write("placeholder const-string not found\n")
    sys.exit(1)
s = s.replace(old, 'const-string p1, "%s"' % hexstr, 1)
open(smali, "w").write(s)
print("injected platform cert (%d bytes)" % (len(hexstr) // 2))
