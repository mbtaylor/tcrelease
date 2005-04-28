
PKG_NAME = stilts
PKG_VERS = 0.1b
USER_DOC = sun256

STARJAVA = /mbt/starjava/java
TTOOLS_DOC = $(STARJAVA)/docs/ttools
STARJAVA_SRC = $(STARJAVA)/source
INSTALL_DIR = /home/mbt/public_html/$(PKG_NAME)
IMAGES = stilts4.gif stilts_mini.gif starlinklogo3.gif
XSLTPROC = java -classpath $(PROC_JAR) XalanProc

PROC_JAR = stilts_proc.jar
PROC_JSRC = XalanProc.java FileChecker.java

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

SCRIPTS = tpipe tcopy votcopy votlint

BUILT_FILES = index.html \
              $(PKG_NAME).zip $(PKG_NAME)_doc.zip $(PKG_NAME)_src.zip \
              $(USER_DOC)/ $(USER_DOC).pdf $(PKG_NAME).version

build: $(BUILT_FILES) $(IMAGES)

STIL_COPIED = $(PROC_JSRC) xhtml.xslt starlinklogo3.gif

$(STIL_COPIED): ../stil/$@
	cp ../stil/$@ .

$(SCRIPTS): $(PKG_NAME).jar script.template
	java -classpath $(PKG_NAME).jar \
             uk.ac.starlink.ttools.build.ScriptWriter \
             -dir . -template script.template \
             uk.ac.starlink.ttools.TablePipe \
             uk.ac.starlink.ttools.TableCopy \
             uk.ac.starlink.ttools.VotCopy \
             uk.ac.starlink.ttools.VotLint
	chmod +x $(SCRIPTS)

$(PKG_NAME).jar:
	rm -rf tmp
	mkdir tmp
	cd tmp; \
        for package in axis fits mirage soapserver table tamfits ttools \
                       util votable; \
        do \
           for jar in $(STARJAVA)/lib/$$package/*.jar; do \
              jar xf $$jar; \
           done \
        done
	cd tmp; \
	rm -rf uk/ac/starlink/fits/*Array* \
               uk/ac/starlink/fits/*Ndx* \
               uk/ac/starlink/util/TestCase* \
               uk/ac/starlink/util/gui \
               uk/ac/starlink/table/gui \
               edu/jhu \
               gov/fnal/eag/healpix \
               javax/vecmath \
               *.properties \
               META-INF; \
        rmdir edu; \
        rmdir gov/fnal/eag gov/fnal gov
	jar cf $@ -C tmp .
	rm -rf tmp

$(PKG_NAME)_src.zip:
	rm -rf tmp
	mkdir tmp
	cd tmp; \
	for package in fits mirage soapserver table tamfits ttools \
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

$(PKG_NAME).zip: $(PKG_NAME).jar $(SCRIPTS)
	zip -qr $@ $(PKG_NAME).jar $(SCRIPTS)

$(PKG_NAME)_doc.zip: $(TTOOLS_DOC)/$(USER_DOC)/ \
                     $(TTOOLS_DOC)/$(USER_DOC).pdf
	jar cMf $@ -C $(TTOOLS_DOC) $(USER_DOC)/ \
                   -C $(TTOOLS_DOC) $(USER_DOC).pdf

$(USER_DOC)/ $(USER_DOC).pdf: $(PKG_NAME)_doc.zip
	jar xf $(PKG_NAME)_doc.zip $@

test: build
	xmllint -noout stilts.xhtml

install: build
	rm -rf $(INSTALL_DIR)/*
	cp index.html $(IMAGES) $(INSTALL_DIR)/
	cp $(PKG_NAME).zip $(PKG_NAME)_doc.zip $(PKG_NAME)_src.zip \
           $(INSTALL_DIR)/
	cd $(INSTALL_DIR); jar xf $(PKG_NAME)_doc.zip

clean:
	rm -rf tmp
	rm -rf $(BUILT_FILES)
	rm -f $(PKG_NAME).jar
	rm -f $(STIL_COPIED)
	rm -f $(PROC_JAR)
	rm -f $(SCRIPTS)

index.html: stilts.xhtml xhtml.xslt $(PROC_JAR) $(PKG_NAME).version \
            $(PKG_NAME).zip $(PKG_NAME)_src.zip $(PKG_NAME)_doc.zip
	$(XSLTPROC) xhtml.xslt stilts.xhtml >$@

$(PKG_NAME).version: makefile
	echo $(PKG_VERS) > $@
	

