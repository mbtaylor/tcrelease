
PKG_NAME = stilts
USER_DOC = sun256

STARJAVA = /mbt/starjava
TTOOLS_DOC = $(STARJAVA)/docs/ttools
STARJAVA_SRC = $(STARJAVA)/source
STARJAVA_LIB = $(STARJAVA)/lib
XDOC_ETC = $(STARJAVA)/etc/xdoc
INSTALL_DIR = /home/mbt/public_html/$(PKG_NAME)
IMAGES = stilts4.gif stilts_mini.gif starlinklogo3.gif
XSLTPROC = java -classpath $(STARJAVA_LIB)/xdoc/xdoc.jar \
                           uk.ac.starlink.xdoc.XalanProc
CHECK_LINKS = java -classpath $(STARJAVA_LIB)/xdoc/xdoc.jar \
                              uk.ac.starlink.xdoc.LinkChecker
USER_DOC_XML = $(STARJAVA_SRC)/ttools/build/docs/$(USER_DOC).xml

default: build

BUILT_FILES = index.html \
              $(PKG_NAME).jar $(PKG_NAME)_jars.zip \
              $(PKG_NAME)_doc.zip $(PKG_NAME)_src.zip \
              $(PKG_NAME) \
              $(USER_DOC)/ $(USER_DOC).pdf

build: $(BUILT_FILES) $(IMAGES)

STIL_COPIED = starlinklogo3.gif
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

# Build standalone jystilts - but help doesn't work
jystilts.jar: $(PKG_NAME).jar
	rm -rf tmp
	mkdir tmp
	/usr/java/jdk1.5.0_10/bin/java -jar \
            /mbt/local/src/jython_installer-2.5.1.jar \
            -s -d tmp -t standalone
	cd tmp; jar xf ../$(PKG_NAME).jar
	cd tmp; jar xf jython.jar
	# cd tmp; /usr/java/jdk1.5.0_10/bin/java -jar jython.jar -c 'import stilts'
	rm tmp/jython.jar
	cp tmp/stilts.py tmp/Lib/
	# mv 'tmp/stilts$$py.class' tmp/Lib/
	cd tmp; jar cfm ../jystilts.jar META-INF/MANIFEST.MF .
	rm -rf tmp

test: docs.dtd $(USER_DOC_XML)
	xmllint -noout stilts.xhtml
	xmllint -noout -valid $(USER_DOC_XML)

test_links: toHTML1.xslt xhtml.xslt stilts.xhtml $(USER_DOC_XML)
	$(CHECK_LINKS) xhtml.xslt stilts.xhtml
	cd $(USER_DOC)/; $(CHECK_LINKS) ../toHTML1.xslt $(USER_DOC_XML)

install: build
	rm -rf $(INSTALL_DIR)/*
	cp index.html $(IMAGES) $(INSTALL_DIR)/
	cp $(PKG_NAME).jar $(PKG_NAME)_jars.zip \
           $(PKG_NAME)_doc.zip $(PKG_NAME)_src.zip \
           $(PKG_NAME) $(INSTALL_DIR)/
	cd $(INSTALL_DIR); jar xf $(PKG_NAME)_doc.zip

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
            $(USER_DOC)/
	$(XSLTPROC) xhtml.xslt stilts.xhtml >$@

