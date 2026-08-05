DMG_FILE = topcat-all.dmg
INSTALL4JC = /Applications/install4j.app/Contents/Resources/app/bin/install4jc

build: dmg

clean:
	rm -f $(DMG_FILE) version-string
	rm -f updates.xml output.txt

dmg: $(DMG_FILE)

# The install4j invocation may need a github token for frequent use
# since there's a limit on anonymous corretto downloads(?),
# -Dinstall4j.githubToken=...,; but when the token expires the build
# may fail in a non-obvious way.
# install4jc -J-Dtopcat.githubToken=... or install4jc_dir/install4j.vmoptions
$(DMG_FILE): is-macos topcat.install4j version-string topcat-extra.jar
	$(INSTALL4JC) -D topcatVersion=`cat version-string` \
                      --mac-keystore-password=`cat certs/keystore-password` \
                      topcat.install4j

# The DMG file has to be built on MacOS using install4j.
is-macos:
	uname | grep -q Darwin

version-string: topcat-extra.jar
	( rm -rf tmp; \
          mkdir tmp; \
          cd tmp; \
          jar xf ../topcat-extra.jar uk/ac/starlink/topcat/version-string; \
          cp uk/ac/starlink/topcat/version-string ../$@ )
	rm -rf tmp

