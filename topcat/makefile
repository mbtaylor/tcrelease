STARJAVA = ../starjava
STARJAVA_SRC = $(STARJAVA)/source
TOPCAT_SRC = $(STARJAVA)/source/topcat
MBT_DIR = /home/mbt
WWW_DIR = $(MBT_DIR)/public_html/topcat
DMG_FILE = topcat-all.dmg
XSLTPROC = java -classpath $(STARJAVA)/lib/xdoc/xdoc.jar \
                           uk.ac.starlink.xdoc.XalanProc
CHECK_LINKS = java8 -classpath $(STARJAVA)/lib/xdoc/xdoc.jar \
                               uk.ac.starlink.xdoc.LinkChecker

LOCAL_WWW = starlinklogo3.png TopCat2.png tc3.png activshot.png plotshot.png \
            errs_sphere1.png aux_sphere2.png errs_2d3.png dens4.png \
            aux_cube5.png v3_banner.png v3.1_banner.png v35_banner.png \
            derriere_err.png gavo_cube2.png dr5plot.png errs_voids.png \
            plot2_banner.png plot2menu.png \
            tc_sok_16.ico colormap_banner.png weight_banner.png

BUILT_FILES = index.html screenshots.html faq.html screenshots_v3.html \
              v4_graphics.html \
              topcat_src.zip sun253.zip topcat-status topcat \
              $(DMG_FILE)

COPIED_DOCS = figures images sun253 sun253.pdf multishot.png
COPIED_LIBS = topcat-full.jar topcat-extra.jar
COPIED_ARCHIVES = starjava.tar.gz
BUILT_ARCHIVES = starjava.zip
COPIED_XDOC = xhtml.xslt faqdoc.dtd faqToHTML.xslt

WWW_FILES = \
   $(LOCAL_WWW) \
   $(BUILT_FILES) \
   $(COPIED_DOCS) \
   $(COPIED_LIBS) \
   $(COPIED_ARCHIVES) \
   $(BUILT_ARCHIVES)

build: $(WWW_FILES) check-dmg-version

install: build
	rm -rf $(WWW_DIR)/*
	cp -r $(WWW_FILES) $(WWW_DIR)

update: build
	cp index.html faq.html $(WWW_DIR)

test: build
	xmllint -noout topcat.xhtml
	xmllint -noout screenshots.xhtml
	xmllint -noout -valid faq.xml
	xmllint -noout -valid to-do.xml
	xmllint -noout screenshots_v3.xhtml
	xmllint -noout v4_graphics.xhtml
	$(CHECK_LINKS) xhtml.xslt topcat.xhtml
	$(CHECK_LINKS) xhtml.xslt screenshots.xhtml
	$(CHECK_LINKS) xhtml.xslt screenshots_v3.xhtml
	$(CHECK_LINKS) xhtml.xslt v4_graphics.xhtml
	$(CHECK_LINKS) faqToHTML.xslt faq.xml

clean:
	rm -rf $(COPIED_DOCS) $(COPIED_LIBS) $(COPIED_ARCHIVES) \
               $(BUILT_ARCHIVES) $(COPIED_XDOC)
	rm -f $(BUILT_FILES)
	rm -rf tmp topcat_src
	rm -f version-string revision-string \
              dmg-version-string dmg-revision-string
	rm -rf output.txt updates.xml

$(COPIED_DOCS):
	cp -r $(TOPCAT_SRC)/build/docs/$@ .

$(COPIED_LIBS):
	cp $(TOPCAT_SRC)/lib/topcat/$@ .

$(COPIED_ARCHIVES):
	cp $(STARJAVA)/source/$@ .

starjava.zip: starjava.tar.gz
	rm -rf tmp
	mkdir tmp
	( cd tmp; \
          tar zxf ../starjava.tar.gz; \
          zip -qr ../starjava.zip . )
	rm -rf tmp

$(COPIED_XDOC): $(STARJAVA)/etc/xdoc/$@
	cp $(STARJAVA)/etc/xdoc/$@ .

index.html: topcat.xhtml xhtml.xslt $(DMG_FILE) \
            $(COPIED_DOCS) $(COPIED_LIBS) $(PROC_JAR) \
            $(COPIED_ARCHIVES) $(BUILT_ARCHIVES) sun253.zip
	xmllint -noout topcat.xhtml
	$(XSLTPROC) xhtml.xslt topcat.xhtml >$@

faq.html: faq.xml faqdoc.dtd faqToHTML.xslt version-string
	xmllint -noout -valid faq.xml
	$(XSLTPROC) -param SOFTWARE_VERSION `cat version-string` \
                faqToHTML.xslt faq.xml >$@

screenshots.html: screenshots.xhtml xhtml.xslt $(COPIED_DOCS)
	xmllint -noout screenshots.xhtml
	$(XSLTPROC) xhtml.xslt screenshots.xhtml >$@

screenshots_v3.html: screenshots_v3.xhtml xhtml.xslt $(COPIED_DOCS)
	xmllint -noout screenshots_v3.xhtml
	$(XSLTPROC) xhtml.xslt screenshots_v3.xhtml >$@

v4_graphics.html: v4_graphics.xhtml xhtml.xslt $(COPIED_DOCS)
	xmllint -noout v4_graphics.xhtml
	$(XSLTPROC) xhtml.xslt v4_graphics.xhtml >$@

topcat: topcat-full.jar
	jar xf topcat-full.jar topcat
	chmod 755 topcat
	touch topcat

dmg: $(DMG_FILE)

check-dmg-version: version-string revision-string \
                   dmg-version-string dmg-revision-string
	diff version-string dmg-version-string
	diff revision-string dmg-revision-string

dmg-version-string dmg-revision-string: $(DMG_FILE)
	rm -f dmg-topcat-extra.jar
	7z x $(DMG_FILE) -so \
             topcat/TOPCAT.app/Contents/Resources/app/topcat-extra.jar \
             >dmg-topcat-extra.jar
	unzip -p dmg-topcat-extra.jar uk/ac/starlink/topcat/version-string \
             >dmg-version-string
	unzip -p dmg-topcat-extra.jar uk/ac/starlink/topcat/revision-string \
             >dmg-revision-string
	echo >>dmg-revision-string
	rm -f dmg-topcat-extra.jar

# The DMG file has to be build on MacOS using install4j.
# If this makefile is running under MacOS, that's what happens.
# Otherwise, a copy in the parent directory is required,
# presumably copied from a MacOS build.
#
# The install4j invocation may need a github token for frequent use
# since there's a limit on anonymous corretto downloads(?),
# -Dinstall4j.githubToken=...,; but when the token expires the build
# may fail in a non-obvious way.
# install4jc -J-Dtopcat.githubToken=... or install4jc_dir/install4j.vmoptions
$(DMG_FILE): topcat.install4j version-string
	if uname | grep -q Darwin; \
        then \
	    install4jc -D topcatVersion=`cat version-string` \
                       --mac-keystore-password=`cat keystore-password` \
                       topcat.install4j; \
        else \
            cp ../$(DMG_FILE) ./; \
        fi

topcat-status: version-string
	rm -f $@
	echo >>$@ "# This file is in java.util.Properties format." 
	echo >>$@ "topcat.latest.version: `cat version-string`"
	echo >>$@ "topcat.latest.date: `date +%Y-%m-%d`"

topcat_src:
	rm -rf topcat_src
	mkdir topcat_src
	starjava_src=`realpath $(STARJAVA_SRC)`; \
	cd topcat_src; \
        for package in astrogrid connect datanode fits mirage plastic \
                       soapserver srb table task topcat ttools util \
                       vo votable; do \
           tar c -C $$starjava_src/$$package/src/main . | tar x; \
        done
	rm -rf `find topcat_src -type d -name .svn`
	find topcat_src -type f \
                        -not \( -name '*.java' -o -name '*.html' \) \
                        -exec rm '{}' ';'
	rm -rf topcat_src/cds
	rm -rf topcat_src/uk/ac/starlink/ttools/build
	rm -rf topcat_src/uk/ac/starlink/topcat/doc
	rm -rf topcat_src/uk/ac/starlink/topcat/func/Splat.java
	rm -rf topcat_src/uk/ac/starlink/util/TestCase.java

topcat_src.zip: topcat_src
	( cd topcat_src; jar cM . ) >$@

sun253.zip: sun253 figures images
	jar cfM sun253.zip sun253 figures images

version-string: topcat-full.jar
	( rm -rf tmp; \
	  mkdir tmp; \
	  cd tmp; \
          jar xf ../topcat-full.jar uk/ac/starlink/topcat/version-string; \
	  cp uk/ac/starlink/topcat/version-string ../$@ )
	rm -rf tmp

revision-string: $(STARJAVA)/bin/gitversion
	(cd $(STARJAVA)/source; ../bin/gitversion) >$@

