#  Makefile for building the STIL web page

PKG_NAME = stil
PKG_VERS = 2.2

STARJAVA = /mbt/starjava/java
STARJAVA_SRC = $(STARJAVA)/source
STARJAVA_LIB = $(STARJAVA)/lib
XSLTSYS_DIR = $(STARJAVA_SRC)/topcat/src/docs
INSTALL_DIR = /home/mbt/public_html/$(PKG_NAME)
COVERIMAGE = stil_arch
IMAGES = stil_large.gif stil_small.gif starlinklogo3.gif $(COVERIMAGE).gif
ENTITIES = tablecopy.out tpipe.out
XSLTPROC = java -classpath $(PROC_JAR) XalanProc
SVG2PNG = java -jar /mbt/local/src/batik-1.5/batik-rasterizer.jar
PNG2GIF = /mbt/local/bin/convert -compress lzw
FOP = java -classpath \
      $(XSLTSYS_DIR)/fop.jar:$(XSLTSYS_DIR)/avalon-framework-cvs-20020806.jar \
      org.apache.fop.apps.Fop -q

EXT_CLASSPATH = $(STARJAVA_LIB)/util/util.jar:$(STARJAVA_LIB)/junit/junit.jar

CODE_TEST = CodeTest
PROC_JAR = stil_proc.jar
TEST_JAR = stil_test.jar
TEST_JSRC = LinkChecker.java $(CODE_TEST).java 
PROC_JSRC = XalanProc.java FileChecker.java

$(TEST_JAR): $(TEST_JSRC) stil.jar
	rm -rf tmp
	mkdir tmp
	javac -sourcepath . \
              -source 1.4 \
              -d tmp \
              -classpath $(EXT_CLASSPATH):stil.jar \
              $(TEST_JSRC)
	jar cf $@ -C tmp .
	rm -rf tmp

$(PROC_JAR): $(PROC_JSRC)
	rm -rf tmp
	mkdir tmp
	javac -sourcepath . \
              -source 1.4 \
              -d tmp \
              $(PROC_JSRC)
	jar cf $@ -C tmp .
	rm -rf tmp

$(COVERIMAGE).png: $(COVERIMAGE).svg
	$(SVG2PNG) -d $(COVERIMAGE).png -m image/png -indexed \
                   -w 575 -h 375 -a 0,0,460,300 -bg 1.255.255.255 \
                   $(COVERIMAGE).svg

$(COVERIMAGE).gif: $(COVERIMAGE).png
	$(PNG2GIF) -transparent '#ffffff' $(COVERIMAGE).png $(COVERIMAGE).gif


BUILT_FILES = sun252.zip javadocs.zip stil_doc.zip stil.jar stil_src.zip \
              sun252.html index.html sun252.pdf stil.version \
              $(COVERIMAGE).gif

COPIED_FILES = toHTML1.xslt toHTML.xslt toFo.xslt docs.dtd \
               LinkChecker.java

toHTML1.xslt toHTML.xslt toFo.xslt docs.dtd: $(XSLTSYS_DIR)/$@
	cp $(XSLTSYS_DIR)/$@ .

LinkChecker.java: $(XSLTSYS_DIR)/../testcases/uk/ac/starlink/topcat/$@
	sed 's/^package .*//' \
            $(XSLTSYS_DIR)/../testcases/uk/ac/starlink/topcat/$@ >$@
              
build: $(BUILT_FILES) $(IMAGES)

install: build
	rm -rf $(INSTALL_DIR)/*
	cp stil_doc.zip stil.jar stil_src.zip $(INSTALL_DIR)
	cd $(INSTALL_DIR); jar xf stil_doc.zip

test: build toHTML.xslt toHTML1.xslt xhtml.xslt docs.dtd $(TEST_JAR)
	xmllint -noout toHTML.xslt
	xmllint -noout toHTML1.xslt
	xmllint -noout xhtml.xslt
	xmllint -noout toJava.xslt
	xmllint -noout stil.xhtml
	xmllint -noout -valid -noent sun252.xml
	xmllint -noout -valid -nowarning $(COVERIMAGE).svg

test_links: toHTML1.xslt xhtml.xslt $(TEST_JAR)
	java -classpath $(TEST_JAR) LinkChecker xhtml.xslt stil.xhtml 
	java -classpath $(TEST_JAR) LinkChecker \
             -param JAVADOCS javadocs/ \
             toHTML1.xslt sun252.xml

clean:
	rm -rf javadocs sun252 stil_src tmp sun252.fo $(COVERIMAGE).png
	rm -f $(BUILT_FILES)
	rm -f $(COPIED_FILES)
	rm -f $(PROC_JAR)
	rm -f $(TEST_JAR)
	rm -f $(CODE_TEST).java
	rm -f $(ENTITIES)

stil.version: makefile
	echo $(PKG_VERS) > $@
	cp $@ $(STARJAVA_SRC)/table/src/resources/uk/ac/starlink/table/

index.html: stil.xhtml xhtml.xslt $(PROC_JAR) stil.version stil_src.zip stil.jar
	$(XSLTPROC) xhtml.xslt stil.xhtml >$@

sun252.html: sun252.xml toHTML1.xslt docs.dtd $(ENTITIES) $(PROC_JAR) \
             $(COVERIMAGE).gif $(PROC_JAR)
	$(XSLTPROC) -param VERSION $(PKG_VERS) \
                    -param JAVADOCS javadocs/ \
                    -param COVERIMAGE $(COVERIMAGE).gif \
                    toHTML1.xslt sun252.xml >$@

sun252: sun252.xml toHTML.xslt toHTML1.xslt docs.dtd $(ENTITIES) \
        $(COVERIMAGE).gif
	rm -rf sun252
	java -classpath $(EXT_CLASSPATH) uk.ac.starlink.util.MultiXML \
             -style toHTML.xslt \
             -param JAVADOCS=../javadocs/ \
             -param VERSION=$(PKG_VERS) \
             -param COVERIMAGE=$(COVERIMAGE).gif \
             sun252.xml sun252
	cp $(COVERIMAGE).gif sun252/

sun252.fo: sun252.xml toFo.xslt docs.dtd $(ENTITIES) $(PROC_JAR) \
           $(COVERIMAGE).svg
	$(XSLTPROC) -param VERSION $(PKG_VERS) \
                    -param JAVADOCS javadocs/ \
                    -param COVERIMAGE $(COVERIMAGE).svg \
                    toFo.xslt sun252.xml >$@

sun252.pdf: sun252.fo $(COVERIMAGE).svg
	$(FOP) -fo sun252.fo -pdf $@

sun252.zip: sun252
	jar cMf sun252.zip sun252/

stil_src:
	rm -rf stil_src
	mkdir stil_src
	cd stil_src; \
        for package in connect fits mirage table ttools util votable; do \
           tar c -C $(STARJAVA_SRC)/$$package/src/main . | tar x; \
        done
	find stil_src -type f \
                      -not \( -name '*.java' -o -name '*.html' \) \
                      -exec rm '{}' ';'
	rmdir `find stil_src -name CVS -type d`
	cd stil_src; rm -r uk/ac/starlink/fits/*Array* \
                           uk/ac/starlink/fits/*Ndx* \
                           uk/ac/starlink/util/TestCase*
	find stil_src/uk/ac/starlink/util/gui/ \
             -type f \
             -not -name "DragListener.java" \
             -exec rm '{}' ';'

stil_src.zip: stil_src
	( cd stil_src; jar cM . ) > $@

stil.jar:
	rm -rf tmp
	mkdir tmp
	cd tmp; \
	for package in connect fits mirage table tamfits ttools util votable;\
        do \
           for jar in $(STARJAVA)/lib/$$package/*.jar; do \
              jar xf $$jar; \
           done \
        done
	cd tmp; \
	jar xf $(STARJAVA)/lib/ant.jar org/apache/tools/bzip2/
	cd tmp; rm -rf uk/ac/starlink/fits/*Array* \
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
                -link http://java.sun.com/j2se/1.4.2/docs/api \
                -link http://andromeda.star.bris.ac.uk/starjavadocs \
                -source 1.4 \
                -overview stil_overview.html \
                -footer "Copyright &#169; 2004 CLRC: \
                         Central Laboratory of the Research Councils. \
                         All rights reserved." \
                -classpath stil.jar \
                -sourcepath stil_src \
                uk.ac.starlink.connect \
                uk.ac.starlink.mirage \
                uk.ac.starlink.table \
                uk.ac.starlink.table.formats \
                uk.ac.starlink.table.gui \
                uk.ac.starlink.table.jdbc \
                uk.ac.starlink.table.join \
                uk.ac.starlink.table.storage \
                uk.ac.starlink.ttools \
                uk.ac.starlink.util \
                uk.ac.starlink.votable \
                uk.ac.starlink.votable.dom \
                $(STARJAVA_SRC)/fits/src/main/uk/ac/starlink/fits/{BintableStarTable,FitsStarTable,FitsTableBuilder,FitsTableSerializer,FitsTableWriter,MappedFile}.java \
                $(STARJAVA_SRC)/util/src/main/uk/ac/starlink/util/gui/DragListener.java


javadocs.zip: javadocs
	jar cMf $@ javadocs

stil_doc.zip: index.html javadocs $(IMAGES) \
              sun252 sun252.html sun252.xml sun252.pdf
	jar cMf $@ index.html javadocs $(IMAGES) \
                   sun252 sun252.html sun252.xml sun252.pdf
           
$(CODE_TEST).java: toJava.xslt docs.dtd sun252.xml $(ENTITIES) $(PROC_JAR)
	$(XSLTPROC) -param CLASSNAME $(CODE_TEST) \
                    toJava.xslt sun252.xml >$@

tablecopy.out: stil.jar
	echo "<![CDATA[" >$@
	echo "% java uk.ac.starlink.table.TableCopy -help" >>$@
	java -classpath stil.jar uk.ac.starlink.table.TableCopy -help >>$@
	echo "]]>" >>$@

tpipe.out: stil.jar
	echo "<![CDATA[" >$@
	echo "% tpipe -help" >>$@
	java -classpath stil.jar uk.ac.starlink.ttools.TablePipe -help >>$@
	echo "]]>" >>$@

