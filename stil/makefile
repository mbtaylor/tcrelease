#  Makefile for building the STIL web page

PKG_NAME = stil
PKG_VERS = 1.0

STARJAVA = /mbt/starjava/java
STARJAVA_SRC = $(STARJAVA)/source
STARJAVA_LIB = $(STARJAVA)/lib
TABLE_DOCS = $(STARJAVA)/source/table/src/docs
INSTALL_DIR = /home/mbt/public_html/$(PKG_NAME)
IMAGES = stil_large.gif stil_small.gif starlinklogo3.gif
SUN_XSLT_ARGS = -stringparam VERSION $(PKG_VERS)

BUILD_JAR = stil_build.jar
JAVA_SRC_FILES = MultiHTML.java DocsTest.java
CLASSPATH = $(STARJAVA_LIB)/util/util.jar:$(STARJAVA_LIB)/junit/junit.jar
JAVA = java -classpath $(BUILD_JAR):$(CLASSPATH)

$(BUILD_JAR): $(JAVA_SRC_FILES)
	rm -rf tmp
	mkdir tmp
	javac -sourcepath . \
              -d tmp \
              -classpath $(CLASSPATH) \
              $(JAVA_SRC_FILES)
	jar cf $(BUILD_JAR) -C tmp .
	rm -rf tmp

BUILT_FILES = sun252.zip javadocs.zip stil_docs.zip stil.jar stil_src.zip \
              sun252.html index.html


              
build: $(BUILT_FILES) $(IMAGES)

install: build
	rm -rf $(INSTALL_DIR)/*
	cp stil_docs.zip stil.jar stil_src.zip $(INSTALL_DIR)
	cd $(INSTALL_DIR); jar xf stil_docs.zip

test: build
	xmllint -noout -valid sun252.xml
	$(JAVA) DocsTest

clean:
	rm -rf javadocs sun252 stil_src tmp 
	rm -f $(BUILT_FILES)
	rm -f $(BUILD_JAR)

sun252.xml: $(TABLE_DOCS)/sun252.xml
	cp $? $@

toHTML1.xslt: $(TABLE_DOCS)/toHTML1.xslt
	cp $? $@

docs.dtd: $(TABLE_DOCS)/docs.dtd
	cp $? $@

index.html: stil.html
	cp stil.html index.html

sun252.html: sun252.xml toHTML1.xslt docs.dtd
	xsltproc $(SUN_XSLT_ARGS) -stringparam JAVADOCS javadocs/ -o $@ \
                 toHTML1.xslt sun252.xml 

sun252: sun252.xml toHTML.xslt $(BUILD_JAR) docs.dtd
	rm -rf sun252
	xsltproc $(SUN_XSLT_ARGS) -stringparam JAVADOCS ../javadocs/ \
                 toHTML.xslt sun252.xml \
               | $(JAVA) MultiHTML - sun252

sun252.zip: sun252
	jar cMf sun252.zip sun252/

stil_src:
	rm -rf stil_src
	mkdir stil_src
	cd stil_src; \
        for package in table fits mirage util votable; do \
           tar c -C $(STARJAVA_SRC)/$$package/src/main . | tar x; \
        done
	find stil_src -type f -not -name '*.java' -exec rm '{}' ';'
	rmdir `find stil_src -name CVS -type d`
	cd stil_src; rm -r uk/ac/starlink/fits/*Array* \
                           uk/ac/starlink/fits/*Ndx* \
                           uk/ac/starlink/util/TestCase*
	find stil_src/uk/ac/starlink/util/gui/ \
             -not -name "DragListener.java" \
             -exec rm '{}' ';'

stil_src.zip: stil_src
	( cd stil_src; jar cMf - . ) > $@

stil.jar:
	rm -rf tmp
	mkdir tmp
	cd tmp; \
	for package in table fits mirage util votable tamfits; do \
           for jar in $(STARJAVA)/lib/$$package/*.jar; do \
              jar xf $$jar; \
           done \
        done
	cd tmp; \
	jar xf $(STARJAVA)/lib/ant.jar org/apache/tools/bzip2/
	cd tmp; rm -r uk/ac/starlink/fits/*Array* \
                      uk/ac/starlink/fits/*Ndx* \
                      uk/ac/starlink/util/TestCase* \
                      package?cache \
                      test \
                      HTMIndexTest.class \
                      META-INF
	jar cf $@ -C tmp .

javadocs: stil.jar stil_src
	rm -rf javadocs
	mkdir javadocs
	javadoc -d javadocs \
                -quiet \
                -windowtitle STIL \
                -doctitle "STIL<br>Starlink Tables Infrastructure Library" \
                -link http://java.sun.com/j2se/1.4/docs/api \
                -link http://andromeda.star.bris.ac.uk/starjavadocs \
                -source 1.4 \
                -overview stil_overview.html \
                -footer "Copyright &#169; 2004 CLRC: \
                         Central Laboratory of the Research Councils. \
                         All rights reserved." \
                -classpath stil.jar \
                -sourcepath stil_src \
                uk.ac.starlink.table \
                uk.ac.starlink.table.formats \
                uk.ac.starlink.table.gui \
                uk.ac.starlink.table.jdbc \
                uk.ac.starlink.table.join \
                uk.ac.starlink.mirage \
                uk.ac.starlink.util \
                uk.ac.starlink.votable \
                $(STARJAVA_SRC)/fits/src/main/uk/ac/starlink/fits/{BintableStarTable,FitsStarTable,FitsTableBuilder,FitsTableSerializer,FitsTableWriter,MappedFile}.java \
                $(STARJAVA_SRC)/util/src/main/uk/ac/starlink/util/gui/DragListener.java


javadocs.zip: javadocs
	jar cMf $@ javadocs

stil_docs.zip: index.html javadocs sun252 sun252.html sun252.xml $(IMAGES)
	jar cMf $@ index.html javadocs sun252 sun252.html sun252.xml $(IMAGES)
           


