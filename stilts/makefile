
PKG_NAME = stilts
PKG_VERS = 1.0b
USER_DOC = sun256

STARJAVA = /mbt/starjava/java
TTOOLS_DOC = $(STARJAVA)/docs/ttools
STARJAVA_SRC = $(STARJAVA)/source
XSLTSYS_DIR = $(STARJAVA_SRC)/topcat/src/docs
INSTALL_DIR = /home/mbt/public_html/$(PKG_NAME)
IMAGES = stilts4.gif stilts_mini.gif starlinklogo3.gif
XSLTPROC = java -classpath $(PROC_JAR) XalanProc
USER_DOC_XML = $(STARJAVA_SRC)/ttools/build/docs/$(USER_DOC).xml

PROC_JAR = stilts_proc.jar
PROC_JSRC = XalanProc.java FileChecker.java
TEST_JAR = stilts_test.jar
TEST_JSRC = LinkChecker.java


default: build

$(PROC_JAR): $(PROC_JSRC)
	rm -rf tmp
	mkdir tmp
	javac -sourcepath . \
              -source 1.4 \
              -d tmp \
              $(PROC_JSRC)
	jar cf $@ -C tmp .
	rm -rf tmp

$(TEST_JAR): $(TEST_JSRC)
	rm -rf tmp
	mkdir tmp
	javac -sourcepath . \
              -source 1.4 \
              -d tmp \
              $(TEST_JSRC)
	jar cf $@ -C tmp .
	rm -rf tmp

SCRIPTS = tpipe tcopy votcopy votlint

BUILT_FILES = index.html \
              $(PKG_NAME).jar $(PKG_NAME)_doc.zip $(PKG_NAME)_src.zip \
              $(PKG_NAME) \
              $(USER_DOC)/ $(USER_DOC).pdf

build: $(BUILT_FILES) $(IMAGES)

STIL_COPIED = $(PROC_JSRC) xhtml.xslt starlinklogo3.gif
XSLTSYS_COPIED = docs.dtd toHTML1.xslt

$(STIL_COPIED): ../stil/$@
	cp ../stil/$@ .

$(XSLTSYS_COPIED): $(XSLTSYS_DIR)/$@
	cp $(XSLTSYS_DIR)/$@ .

LinkChecker.java: $(XSLTSYS_DIR)/../testcases/uk/ac/starlink/topcat/$@
	sed 's/^package .*//' \
            $(XSLTSYS_DIR)/../testcases/uk/ac/starlink/topcat/$@ >$@

$(PKG_NAME).jar:
	rm -rf tmp
	mkdir tmp
	cd tmp; \
        jar xf $(STARJAVA)/lib/ttools/$(PKG_NAME).jar; \
	rm -rf uk/ac/starlink/fits/*Array* \
               uk/ac/starlink/fits/*Ndx* \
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
	for package in fits mirage pal soapserver table task ttools \
                       util votable; do \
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

$(PKG_NAME).tar.gz: $(PKG_NAME).jar $(SCRIPTS)
	tar zcf $@ $(PKG_NAME).jar $(SCRIPTS)

$(PKG_NAME)_doc.zip: $(TTOOLS_DOC)/$(USER_DOC)/ \
                     $(TTOOLS_DOC)/$(USER_DOC).pdf
	jar cMf $@ -C $(TTOOLS_DOC) $(USER_DOC)/ \
                   -C $(TTOOLS_DOC) $(USER_DOC).pdf

$(USER_DOC)/ $(USER_DOC).pdf: $(PKG_NAME)_doc.zip
	jar xf $(PKG_NAME)_doc.zip $@

test: docs.dtd $(USER_DOC_XML)
	xmllint -noout stilts.xhtml
	xmllint -noout -valid $(USER_DOC_XML)

test_links: toHTML1.xslt xhtml.xslt stilts.xhtml $(USER_DOC_XML) $(TEST_JAR)
	java -classpath $(TEST_JAR) LinkChecker xhtml.xslt stilts.xhtml
	java -classpath $(TEST_JAR) LinkChecker toHTML1.xslt $(USER_DOC_XML)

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
	rm -f $(XSLTSYS_COPIED) LinkChecker.java
	rm -f $(PROC_JAR) $(TEST_JAR)
	rm -f $(SCRIPTS)

index.html: stilts.xhtml xhtml.xslt \
            $(PROC_JAR) \
            $(PKG_NAME).jar $(PKG_NAME)_src.zip $(PKG_NAME)_doc.zip \
            $(USER_DOC)/
	$(XSLTPROC) xhtml.xslt stilts.xhtml >$@

$(PKG_NAME).version: makefile
	echo $(PKG_VERS) > $@

