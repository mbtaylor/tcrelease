STARJAVA = /mbt/starjava
STARJAVA_SRC = $(STARJAVA)/source
TOPCAT_SRC = $(STARJAVA)/source/topcat
STARJAVA_EXPORT = /mbt/user/ftp/pub/star/starjava
MBT_DIR = /home/mbt
WWW_DIR = $(MBT_DIR)/public_html/topcat
XSLTPROC = java -classpath $(STARJAVA)/lib/xdoc/xdoc.jar \
                           uk.ac.starlink.xdoc.XalanProc
CHECK_LINKS = java17 -classpath $(STARJAVA)/lib/xdoc/xdoc.jar \
                                uk.ac.starlink.xdoc.LinkChecker
# Note 1.8.0_25 apparently failed to sign my jars, don't know why
JARSIGNER = jarsigner
# TSA = http://sha256timestamp.ws.symantec.com/sha256/timestamp
# TSA = http://timestamp.comodoca.com
TSA = http://timestamp.sectigo.com

LOCAL_WWW = topcat-lite.jnlp topcat-full.jnlp topcat-demo.jnlp \
            starlinklogo3.png TopCat2.png tc3.png activshot.png plotshot.png \
            errs_sphere1.png aux_sphere2.png errs_2d3.png dens4.png \
            aux_cube5.png v3_banner.png v3.1_banner.png v35_banner.png \
            derriere_err.png gavo_cube2.png dr5plot.png errs_voids.png \
            plot2_banner.png plot2menu.png topcat-all.dmg \
            tc_sok_16.ico colormap_banner.png weight_banner.png

BUILT_FILES = index.html screenshots.html faq.html screenshots_v3.html \
              v4_graphics.html \
              topcat_src.zip sun253.zip topcat-status topcat \
              topcat-all.dmg

# Some of these files copied from starjava must be built using special
# ant targets - a standard ant build install will not generate them.
# The relevant targets are:
#    export-full (top level) - builds starjava.tar.gz
#    build-standalone (topcat) - builds topcat-{full,lite,extra}.jar
#    docs-pdf (topcat) - builds sun253.pdf


COPIED_DOCS = figures images sun253 sun253.pdf multishot.png
COPIED_LIBS = topcat-full.jar topcat-lite.jar topcat-extra.jar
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

build: $(WWW_FILES)

install: build
	rm -rf $(WWW_DIR)/*
	cp -r $(WWW_FILES) $(WWW_DIR)

update: build
	cp index.html faq.html $(WWW_DIR)

# Note they need to be unsigned to start with, so do ant build-standalone
# in /mbt/starjava/source/topcat, but *not* a subsequent ant install.
signed-jars: $(TOPCAT_SRC)/lib/topcat/topcat-full.jar \
             $(TOPCAT_SRC)/lib/topcat/topcat-lite.jar \
             $(TOPCAT_SRC)/lib/topcat/topcat-extra.jar
	$(JARSIGNER) \
            -keystore $(MBT_DIR)/certs/sectigo-uob.p12 \
            -storetype pkcs12 \
            -tsa $(TSA) \
            -signedjar topcat-lite.jar \
            $(TOPCAT_SRC)/lib/topcat/topcat-lite.jar \
            uob
	$(JARSIGNER) \
            -keystore $(MBT_DIR)/certs/sectigo-uob.p12 \
            -storetype pkcs12 \
            -tsa $(TSA) \
            -signedjar topcat-full.jar \
            $(TOPCAT_SRC)/lib/topcat/topcat-full.jar \
            uob
	$(JARSIGNER) \
            -keystore $(MBT_DIR)/certs/sectigo-uob.p12 \
            -storetype pkcs12 \
            -tsa $(TSA) \
            -signedjar topcat-extra.jar \
            $(TOPCAT_SRC)/lib/topcat/topcat-extra.jar \
            uob
	$(JARSIGNER) -verify topcat-lite.jar
	$(JARSIGNER) -verify topcat-full.jar
	$(JARSIGNER) -verify topcat-extra.jar

test: build
	xmllint -noout topcat.xhtml
	xmllint -noout screenshots.xhtml
	xmllint -noout -valid faq.xml
	xmllint -noout -valid to-do.xml
	xmllint -noout screenshots_v3.xhtml
	xmllint -noout v4_graphics.xhtml
	xmllint -noout topcat-lite.jnlp
	xmllint -noout topcat-full.jnlp
	xmllint -noout topcat-demo.jnlp
	$(CHECK_LINKS) xhtml.xslt topcat.xhtml
	$(CHECK_LINKS) xhtml.xslt screenshots.xhtml
	$(CHECK_LINKS) xhtml.xslt screenshots_v3.xhtml
	$(CHECK_LINKS) xhtml.xslt v4_graphics.xhtml
	$(CHECK_LINKS) faqToHTML.xslt faq.xml

clean:
	rm -rf $(COPIED_DOCS) $(COPIED_LIBS) $(COPIED_ARCHIVES) \
               $(BUILT_ARCHIVES) $(COPIED_XDOC)
	rm -f $(BUILT_FILES)
	rm -rf tmp topcat_src version-string
	rm -rf output.txt updates.xml

$(COPIED_DOCS):
	cp -r $(TOPCAT_SRC)/build/docs/$@ .

$(COPIED_LIBS):
	cp $(TOPCAT_SRC)/lib/topcat/$@ .

$(COPIED_ARCHIVES):
	cp $(STARJAVA_EXPORT)/$@ .

starjava.zip: starjava.tar.gz
	rm -rf tmp
	mkdir tmp
	( cd tmp; \
          tar zxf ../starjava.tar.gz; \
          zip -qr ../starjava.zip . )
	rm -rf tmp

$(COPIED_XDOC): $(STARJAVA)/etc/xdoc/$@
	cp $(STARJAVA)/etc/xdoc/$@ .

index.html: topcat.xhtml xhtml.xslt \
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

topcat: topcat-lite.jar
	jar xf topcat-lite.jar topcat
	chmod 755 topcat
	touch topcat

dmg: topcat-all.dmg

topcat-all.dmg: topcat.install4j version-string
	# may need a github token for frequent use, -Dinstall4j.githubToken=...
	# Try install4jc -J-Dtopcat.githubToken=...
	# install4jc_dir/install4j.vmoptions works too ... till it expires
	install4jc -D topcatVersion=`cat version-string` topcat.install4j

topcat-status: version-string
	rm -f $@
	echo >>$@ "# This file is in java.util.Properties format." 
	echo >>$@ "topcat.latest.version: `cat version-string`"
	echo >>$@ "topcat.latest.date: `date +%Y-%m-%d`"

topcat_src:
	rm -rf topcat_src
	mkdir topcat_src
	cd topcat_src; \
        for package in astrogrid connect datanode fits mirage plastic \
                       soapserver srb table task topcat ttools util \
                       vo votable; do \
           tar c -C $(STARJAVA_SRC)/$$package/src/main . | tar x; \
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

