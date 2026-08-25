STARJAVA = ../starjava
STARJAVA_SRC = $(STARJAVA)/source
TOPCAT_SRC = $(STARJAVA)/source/topcat
WWW_PAGES_DIR = pages
WWW_ARCHIVE_DIR = archive
WWW_ARCHIVE_SUBDIR = archive/v`cat version-string`
WWW_ARCHIVE_FILES = topcat-full.jar topcat-all.dmg \
                    topcat topcat_src.zip starjava.zip \
                    sun253.pdf sun253.zip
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
COPIED_LIBS = topcat-full.jar
COPIED_ARCHIVES = starjava.tar.gz
BUILT_ARCHIVES = starjava.zip
COPIED_XDOC = xhtml.xslt faqdoc.dtd faqToHTML.xslt

WWW_FILES = \
   $(LOCAL_WWW) \
   $(BUILT_FILES) \
   $(COPIED_DOCS) \
   $(COPIED_LIBS) \
   $(BUILT_ARCHIVES)

build: $(WWW_FILES) check-dmg-version

$(WWW_PAGES_DIR): $(WWW_FILES)
	rm -rf $(WWW_PAGES_DIR)
	mkdir -p $(WWW_PAGES_DIR)
	cp -r $(WWW_FILES) $(WWW_PAGES_DIR)

$(WWW_ARCHIVE_DIR): $(WWW_PAGES_DIR) version-string
	rm -rf $(WWW_ARCHIVE_DIR)
	mkdir -p $(WWW_ARCHIVE_SUBDIR)
	for f in $(WWW_ARCHIVE_FILES); \
	do \
	   cp $(WWW_PAGES_DIR)/$$f $(WWW_ARCHIVE_SUBDIR)/; \
	done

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
	rm -rf $(COPIED_DOCS) $(COPIED_LIBS) $(COPIED_ARCHIVES)
	rm -rf $(WWW_PAGES_DIR) $(WWW_ARCHIVE_DIR)
	rm -f  $(COPIED_XDOC)
	rm -f  $(BUILT_FILES) $(BUILT_ARCHIVES)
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

$(COPIED_XDOC): $(STARJAVA)/etc/xdoc/$@
	cp $(STARJAVA)/etc/xdoc/$@ .

# Although starjava.zip is built by the starjava build, ant is not capable
# of retaining the file permissions in the zip file, so we have to rebuild
# it here from the tar file instead.
starjava.zip: starjava.tar.gz
	rm -rf tmp
	mkdir tmp
	( cd tmp; \
          tar zxf ../starjava.tar.gz; \
          zip -qr ../starjava.zip . )
	rm -rf tmp

index.html: topcat.xhtml xhtml.xslt $(DMG_FILE) \
            $(COPIED_DOCS) $(COPIED_LIBS) $(PROC_JAR) \
            $(BUILT_ARCHIVES) sun253.zip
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

check-dmg-version: version-string revision-string \
                   dmg-version-string dmg-revision-string
	diff version-string dmg-version-string
	diff revision-string dmg-revision-string

dmg-version-string dmg-revision-string: $(DMG_FILE)
	rm -f dmg-topcat-full.jar
	7z x $(DMG_FILE) -so \
             topcat/TOPCAT.app/Contents/Resources/app/topcat-full.jar \
             >dmg-topcat-full.jar
	unzip -p dmg-topcat-full.jar uk/ac/starlink/topcat/version-string \
             >dmg-version-string
	unzip -p dmg-topcat-full.jar uk/ac/starlink/topcat/revision-string \
             >dmg-revision-string
	echo >>dmg-revision-string
	rm -f dmg-topcat-full.jar

# The DMG file has to be build on MacOS using install4j.
# This target copies it from the sibling dmg directory.
# How it gets there is not automated: on MacOS you can use the
# makefile target in that directory, on other platforms you'd have to
# manually copy it in.
$(DMG_FILE): ../dmg/$(DMG_FILE)
	cp ../dmg/$@ ./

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
	unzip -p topcat-full.jar uk/ac/starlink/topcat/version-string >$@

revision-string: $(STARJAVA)/bin/gitversion
	(cd $(STARJAVA)/source; ../bin/gitversion) >$@

