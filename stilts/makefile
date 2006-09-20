
PKG_NAME = stilts
USER_DOC = sun256

STARJAVA = /mbt/starjava/java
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
              $(PKG_NAME).jar $(PKG_NAME)_doc.zip $(PKG_NAME)_src.zip \
              $(PKG_NAME) \
              $(USER_DOC)/ $(USER_DOC).pdf

build: $(BUILT_FILES) $(IMAGES)

STIL_COPIED = starlinklogo3.gif
XDOC_ETC_FILES = docs.dtd toHTML1.xslt xhtml.xslt

$(STIL_COPIED): ../stil/$@
	cp ../stil/$@ .

$(XDOC_ETC_FILES): $(XDOC_ETC)/$@
	cp $(XDOC_ETC)/$@ .

$(PKG_NAME).jar:
	rm -rf tmp
	mkdir tmp
	cp $(STARJAVA)/source/src/etc/LICENCE.txt tmp/
	cd tmp; \
        jar xf $(STARJAVA)/lib/ttools/$(PKG_NAME).jar; \
	rm -rf uk/ac/starlink/fits/*FitsArray* \
               uk/ac/starlink/fits/*FitsNdx* \
               uk/ac/starlink/util/TestCase* \
               uk/ac/starlink/util/gui \
               uk/ac/starlink/table/gui \
               *.properties; \
        chmod +x stilts; \
        jar cmf META-INF/MANIFEST.MF ../$(PKG_NAME).jar .
	rm -r tmp

$(PKG_NAME): $(PKG_NAME).jar
	unzip $(PKG_NAME).jar $(PKG_NAME)
	touch $(PKG_NAME)

$(PKG_NAME)_src.zip:
	rm -rf tmp
	mkdir tmp
	cd tmp; \
	for package in fits mirage pal plastic soapserver table task ttools \
                       util vo votable; do \
            tar c -C $(STARJAVA_SRC)/$$package/src/main . | tar x; \
        done
	find tmp -type f \
                 -not \( -name '*.java' -o -name '*.html' \) \
                 -exec rm '{}' ';'
	rmdir `find tmp -name CVS -type d`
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

test: docs.dtd $(USER_DOC_XML)
	xmllint -noout stilts.xhtml
	xmllint -noout -valid $(USER_DOC_XML)

test_links: toHTML1.xslt xhtml.xslt stilts.xhtml $(USER_DOC_XML)
	$(CHECK_LINKS) xhtml.xslt stilts.xhtml
	$(CHECK_LINKS) toHTML1.xslt $(USER_DOC_XML)

install: build
	rm -rf $(INSTALL_DIR)/*
	cp index.html $(IMAGES) $(INSTALL_DIR)/
	cp $(PKG_NAME).jar $(PKG_NAME)_doc.zip $(PKG_NAME)_src.zip \
           $(PKG_NAME) $(INSTALL_DIR)/
	cd $(INSTALL_DIR); jar xf $(PKG_NAME)_doc.zip

clean:
	rm -rf tmp
	rm -rf $(BUILT_FILES)
	rm -f $(PKG_NAME).jar
	rm -f $(STIL_COPIED)
	rm -f $(XDOC_ETC_FILES)
	rm -f $(SCRIPTS)

index.html: stilts.xhtml xhtml.xslt \
            $(PKG_NAME).jar $(PKG_NAME)_src.zip $(PKG_NAME)_doc.zip \
            $(USER_DOC)/
	$(XSLTPROC) xhtml.xslt stilts.xhtml >$@

