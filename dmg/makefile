# This makefile pulls almost everything it needs from the supplied
# topcat-extra.jar file to make a DMG.
# The only things it gets from ../starjava are application icons.
# With a small amount of effort that could be rectified.

DMG_FILE = topcat-all.dmg
INSTALL4JC = /Applications/install4j.app/Contents/Resources/app/bin/install4jc
JARDIR = jar-contents
VERSION_STRING = $(JARDIR)/uk/ac/starlink/topcat/version-string
JAR_CONTENT_FILES = $(VERSION_STRING) \
                    $(JARDIR)/topcat $(JARDIR)/stilts \
                    $(JARDIR)/uk/ac/starlink/ttools/sun256 \
                    $(JARDIR)/uk/ac/starlink/topcat/sun253 \
                    $(JARDIR)/uk/ac/starlink/topcat/images \
                    $(JARDIR)/uk/ac/starlink/topcat/figures

build: dmg

clean:
	rm -f $(DMG_FILE)
	rm -rf $(JARDIR)
	rm -f updates.xml output.txt

dmg: $(DMG_FILE)

# The install4j invocation may need a github token for frequent use
# since there's a limit on anonymous corretto downloads(?),
# -Dinstall4j.githubToken=...,; but when the token expires the build
# may fail in a non-obvious way.
# install4jc -J-Dtopcat.githubToken=... or install4jc_dir/install4j.vmoptions
$(DMG_FILE): is-macos topcat.install4j topcat-extra.jar $(JAR_CONTENT_FILES)
	$(INSTALL4JC) -D topcatVersion=`cat $(VERSION_STRING)` \
                      --mac-keystore-password=`cat certs/keystore-password` \
                      topcat.install4j
	# I copied these from install4j docs to verify signature/notarization
	codesign -vv $(DMG_FILE)
	spctl -a -t open --context context:primary-signature -vv $(DMG_FILE)

# The DMG file has to be built on MacOS using install4j.
is-macos:
	uname | grep -q Darwin

$(JAR_CONTENT_FILES) $(JARDIR): topcat-extra.jar
	rm -rf $(JARDIR)
	mkdir -p $(JARDIR)
	cd $(JARDIR); \
        files=`echo $(JAR_CONTENT_FILES) | sed 's%$(JARDIR)/%%g'`; \
        jar xf ../topcat-extra.jar $$files; \
        touch $$files
