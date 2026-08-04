
PKG_NAME = stilts
USER_DOC = sun256

STARJAVA = /mbt/starjava
TTOOLS_DOC = $(STARJAVA)/docs/ttools
STARJAVA_SRC = $(STARJAVA)/source
STARJAVA_LIB = $(STARJAVA)/lib
XDOC_ETC = $(STARJAVA)/etc/xdoc
INSTALL_DIR = /home/mbt/public_html/$(PKG_NAME)
IMAGES = stilts4.png stilts_mini.png starlinklogo3.png lionStilts.jpeg
XSLTPROC = java -classpath $(STARJAVA_LIB)/xdoc/xdoc.jar \
                           uk.ac.starlink.xdoc.XalanProc
CHECK_LINKS = java8 -classpath $(STARJAVA_LIB)/xdoc/xdoc.jar \
                              uk.ac.starlink.xdoc.LinkChecker
USER_DOC_XML = $(STARJAVA_SRC)/ttools/build/docs/$(USER_DOC).xml
PLOT2DATA_SRC = /mbt/data/plot2data
PLOT2DATA_DEST = /home/mbt/public_html/stilts/plot2data
LICENSE = LICENSE.txt

default: build

BUILT_FILES = index.html \
              $(PKG_NAME).jar $(PKG_NAME)_jars.zip jystilts.jar \
              $(PKG_NAME)_doc.zip $(PKG_NAME)_src.zip \
              $(PKG_NAME) \
              $(USER_DOC)/ $(USER_DOC).pdf \
              $(LICENSE)

build: $(BUILT_FILES) $(IMAGES)

STIL_COPIED = starlinklogo3.png
XDOC_ETC_FILES = docs.dtd toHTML1.xslt xhtml.xslt

$(STIL_COPIED): ../stil/$@
	cp ../stil/$@ .

$(XDOC_ETC_FILES): $(XDOC_ETC)/$@
	cp $(XDOC_ETC)/$@ .

$(PKG_NAME): $(PKG_NAME).jar
	rm -f $(PKG_NAME)
	unzip $(PKG_NAME).jar $(PKG_NAME)
	touch $(PKG_NAME)
	chmod +x $(PKG_NAME)

$(PKG_NAME).jar $(PKG_NAME)_jars.zip:
	cp $(STARJAVA_LIB)/ttools/$@ .

$(PKG_NAME)_src.zip:
	rm -rf tmp
	mkdir tmp
	cd tmp; \
	for package in fits mirage pal plastic soapserver table task ttools \
                       util vo votable; do \
            tar c -C $(STARJAVA_SRC)/$$package/src/main . | tar x; \
        done
	rm -rf `find . -type d -name .svn`
	find tmp -type f \
                 -not \( -name '*.java' -o -name '*.html' \) \
                 -exec rm '{}' ';'
	cd tmp; rm -rf uk/ac/starlink/fits/*Array* \
                       uk/ac/starlink/fits/*Ndx* \
                       uk/ac/starlink/util.TestCase* \
                       uk/ac/starlink/util/gui \
                       uk/ac/starlink/table/gui
	jar cMf $@ -C tmp uk
	rm -r tmp

$(PKG_NAME)_doc.zip: $(TTOOLS_DOC)/$(USER_DOC)/ \
                     $(TTOOLS_DOC)/$(USER_DOC).pdf
	jar cMf $@ -C $(TTOOLS_DOC) $(USER_DOC)/ \
                   -C $(TTOOLS_DOC) $(USER_DOC).pdf

$(USER_DOC)/ $(USER_DOC).pdf: $(PKG_NAME)_doc.zip
	jar xf $(PKG_NAME)_doc.zip $@

$(LICENSE): $(TTOOLS_DOC)/$(LICENSE)
	cp $(TTOOLS_DOC)/$(LICENSE) ./

jystilts.jar: $(PKG_NAME).jar
	rm -rf tmp
	mkdir tmp
	cd tmp; jar xf ../$(PKG_NAME).jar
	cd tmp; jar xf $(STARJAVA)/lib/ttools/jython-standalone-2.7.2.jar
	cp tmp/stilts.py tmp/Lib/
	cd tmp; jar cfm ../jystilts.jar META-INF/MANIFEST.MF .
	rm -rf tmp

test: docs.dtd $(USER_DOC_XML)
	xmllint -noout stilts.xhtml
	xmllint -noout -valid $(USER_DOC_XML)

test_links: toHTML1.xslt xhtml.xslt stilts.xhtml $(USER_DOC_XML)
	$(CHECK_LINKS) xhtml.xslt stilts.xhtml
	cd $(USER_DOC)/; $(CHECK_LINKS) ../toHTML1.xslt $(USER_DOC_XML)

test_examples:
	rm -rf tmp
	mkdir tmp
	java -classpath stilts.jar uk.ac.starlink.ttools.build.Plot2Example \
             -dataDir $(PLOT2DATA_DEST) -outDir tmp -mode write
	for f in `cat tmp/plot2-figs.lis`; do \
           diff -q tmp/$$f $(USER_DOC)/$$f || exit 1; \
        done && \
	rm -rf tmp

install: build
	rm -rf $(INSTALL_DIR)/*
	cp index.html $(IMAGES) $(INSTALL_DIR)/
	cp $(PKG_NAME).jar $(PKG_NAME)_jars.zip jystilts.jar \
           $(PKG_NAME)_doc.zip $(PKG_NAME)_src.zip $(LICENSE) \
           $(PKG_NAME) $(INSTALL_DIR)/
	cd $(INSTALL_DIR); jar xf $(PKG_NAME)_doc.zip
	mkdir -p $(PLOT2DATA_DEST)
	java -classpath stilts.jar uk.ac.starlink.ttools.build.Plot2Example \
             -mode copydata \
             -dataUrl file://localhost$(PLOT2DATA_SRC)/ \
             -dataDir $(PLOT2DATA_DEST)

update: build
	cp index.html $(INSTALL_DIR)

plot2data: build
	mkdir -p $(PLOT2DATA_DEST)
	java -classpath stilts.jar uk.ac.starlink.ttools.build.Plot2Example \
             -mode copydata \
             -dataUrl file://localhost$(PLOT2DATA_SRC)/ \
             -dataDir $(PLOT2DATA_DEST)

clean:
	rm -rf tmp
	rm -rf $(BUILT_FILES)
	rm -f $(STIL_COPIED)
	rm -f $(XDOC_ETC_FILES)
	rm -f $(SCRIPTS)
	rm -f jystilts.jar

index.html: stilts.xhtml xhtml.xslt $(USER_DOC).pdf \
            $(PKG_NAME).jar $(PKG_NAME)_jars.zip \
            $(PKG_NAME)_src.zip $(PKG_NAME)_doc.zip \
            jystilts.jar $(LICENSE) $(USER_DOC)/
	$(XSLTPROC) xhtml.xslt stilts.xhtml >$@

