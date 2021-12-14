#  Makefile for building the STIL web page

PKG_NAME = stil
PKG_VERS = "4.0-4+"
PKG_VERS_ = 4.0.4+
PKG_DATE = "15 October 2021"

ARTIFACT_PKG = stil-$(PKG_VERS_)
ARTIFACTS = $(ARTIFACT_PKG).jar \
            $(ARTIFACT_PKG)-sources.jar \
            $(ARTIFACT_PKG)-javadoc.jar

# See https://central.sonatype.org/publish/publish-manual/
# Uses gpg and ~/.m2/settings.xml
SIGN_AND_DEPLOY = \
    mvn gpg:sign-and-deploy-file \
       -Durl=https://s01.oss.sonatype.org/service/local/staging/deploy/maven2/ \
       -DrepositoryId=ossrh -DpomFile=pom.xml

STARJAVA = /mbt/starjava
STARJAVA_SRC = $(STARJAVA)/source
STARJAVA_LIB = $(STARJAVA)/lib
XDOC_LIB = $(STARJAVA)/lib/xdoc
XDOC_ETC = $(STARJAVA)/etc/xdoc
INSTALL_DIR = /home/mbt/public_html/$(PKG_NAME)
COVERIMAGE = stil_arch
STYLESHEET = sun-style.css
IMAGES = stil_large.png stil_small.png starlinklogo3.png $(COVERIMAGE).png
XSLTPROC = java -classpath $(STARJAVA_LIB)/xdoc/xdoc.jar \
                           uk.ac.starlink.xdoc.XalanProc
CHECK_LINKS = java -classpath $(STARJAVA_LIB)/xdoc/xdoc.jar \
                              uk.ac.starlink.xdoc.LinkChecker
SVG2PNG = java -jar /mbt/local/src/batik-1.6/batik-rasterizer.jar
FOP = java -classpath \
      $(XDOC_LIB)/fop.jar:$(XDOC_LIB)/avalon-framework-cvs-20020806.jar \
      org.apache.fop.apps.Fop -q

EXT_CLASSPATH = $(STARJAVA_LIB)/util/util.jar:$(STARJAVA_LIB)/xdoc/xdoc.jar:$(STARJAVA_LIB)/junit/junit.jar
STILTS_JAR = $(STARJAVA_LIB)/ttools/stilts-app.jar

CODE_TEST = CodeTest
TEST_JAR = stil_test.jar
TEST_JSRC = $(CODE_TEST).java 

default: build

$(TEST_JAR): $(TEST_JSRC) stil.jar
	rm -rf tmp
	mkdir tmp
	javac -sourcepath . \
              -source 1.8 \
              -d tmp \
              -classpath $(EXT_CLASSPATH):stil.jar \
              $(TEST_JSRC)
	jar cf $@ -C tmp .
	rm -rf tmp

$(COVERIMAGE).png: $(COVERIMAGE).svg
	$(SVG2PNG) -d $(COVERIMAGE).png -m image/png -indexed 8 \
                   -bg 1.255.255.255 \
                   $(COVERIMAGE).svg

$(COVERIMAGE).pdf: $(COVERIMAGE).svg
	inkscape $(COVERIMAGE).svg --export-pdf=$@

BUILT_FILES = sun252.zip javadocs.zip stil_doc.zip stil.jar stil_jars.zip \
              stil_src.zip sun252.html index.html sun252.pdf stil.version \
              $(COVERIMAGE).png \
              $(ARTIFACTS) pom.xml

XDOC_ETC_FILES = toHTML1.xslt toHTML.xslt toFo.xslt xhtml.xslt docs.dtd \
                 $(STYLESHEET)

HANDLER_DOCS = in-ascii.xml \
               in-cdf.xml \
               in-colfits-basic.xml \
               in-csv.xml \
               in-ecsv.xml \
               in-pds4.xml \
               in-parquet.xml \
               in-feather.xml \
               in-fits.xml \
               in-mrt.xml \
               in-gbin.xml \
               in-ipac.xml \
               in-tst.xml \
               in-votable.xml \
               in-wdc.xml \
               out-ascii.xml \
               out-csv.xml \
               out-colfits-plus.xml \
               out-ecsv.xml \
               out-parquet.xml \
               out-feather.xml \
               out-fits-plus.xml \
               out-html.xml \
               out-ipac.xml \
               out-latex.xml \
               out-mirage.xml \
               out-text.xml \
               out-tst.xml \
               out-votable.xml \

$(HANDLER_DOCS): $(STILTS_JAR)
	java -Djava.awt.headless=true \
             -classpath $(STILTS_JAR) \
             uk.ac.starlink.ttools.build.HandlerDoc -files

scheme-docs.xml: $(STILTS_JAR)
	java -Djava.awt.headless=true \
             -classpath $(STILTS_JAR) \
             uk.ac.starlink.ttools.build.SchemeDoc -stil -nostilts \
             >$@

$(XDOC_ETC_FILES): $(XDOC_ETC)/$@
	cp $(XDOC_ETC)/$@ .

build: $(BUILT_FILES) $(IMAGES)

install: build
	rm -rf $(INSTALL_DIR)/*
	cp stil_doc.zip stil.jar stil_jars.zip stil_src.zip \
           $(INSTALL_DIR)
	cd $(INSTALL_DIR); jar xf stil_doc.zip

pom.xml: pom.xml.in
	sed 's/PKG_VERSION/$(PKG_VERS_)/g' <$< >$@

# First you will be asked for GPG password (it's the same as andromeda login)
# Sonatype username is mbtaylor.
uploadmaven: $(ARTIFACTS) pom.xml
	$(SIGN_AND_DEPLOY) -Dfile=$(ARTIFACT_PKG).jar
	$(SIGN_AND_DEPLOY) -Dfile=$(ARTIFACT_PKG)-sources.jar \
                           -Dclassifier=sources
	$(SIGN_AND_DEPLOY) -Dfile=$(ARTIFACT_PKG)-javadoc.jar \
                           -Dclassifier=javadoc
	@echo
	@echo "Now close and release from staging repository https://s01.oss.sonatype.org/"
	@echo "see https://central.sonatype.org/publish/release/"

test: build toHTML.xslt toHTML1.xslt xhtml.xslt docs.dtd $(TEST_JAR)
	xmllint -noout toHTML.xslt
	xmllint -noout toHTML1.xslt
	xmllint -noout xhtml.xslt
	xmllint -noout toJava.xslt
	xmllint -noout stil.xhtml
	xmllint -noout -valid -noent sun252.xml
	xmllint -noout -valid -nowarning $(COVERIMAGE).svg

test_links: toHTML1.xslt xhtml.xslt $(TEST_JAR)
	$(CHECK_LINKS) xhtml.xslt stil.xhtml 
	$(CHECK_LINKS) -param JAVADOCS javadocs/ toHTML1.xslt sun252.xml

clean:
	rm -rf javadocs sun252 stil_src tmp sun252.fo $(COVERIMAGE).png
	rm -f $(BUILT_FILES) $(HANDLER_DOCS) scheme-docs.xml
	rm -f $(XDOC_ETC_FILES)
	rm -f $(TEST_JAR)
	rm -f $(CODE_TEST).java
	rm -f $(ARTIFACTS) $(ARTIFACTS:=.asc) pom.xml pom.xml.asc

stil.version: makefile
	echo $(PKG_VERS) > $@
	cp $@ $(STARJAVA_SRC)/table/src/resources/uk/ac/starlink/table/

index.html: stil.xhtml xhtml.xslt stil.version stil_src.zip stil.jar \
            stil_jars.zip
	$(XSLTPROC) -param VERSION $(PKG_VERS) \
                    -param DATE $(PKG_DATE) \
                    xhtml.xslt stil.xhtml >$@

sun252.html: sun252.xml docs.dtd $(HANDLER_DOCS) scheme-docs.xml \
             toHTML1.xslt $(COVERIMAGE).png $(STYLESHEET)
	$(XSLTPROC) -param VERSION $(PKG_VERS) \
                    -param JAVADOCS javadocs/ \
                    -param COVERIMAGE $(COVERIMAGE).png \
                    -param CSS_HREF $(STYLESHEET) \
                    toHTML1.xslt sun252.xml >$@

sun252: sun252.xml docs.dtd $(HANDLER_DOCS) scheme-docs.xml \
        toHTML.xslt toHTML1.xslt $(COVERIMAGE).png $(STYLESHEET)
	rm -rf sun252
	java -classpath $(EXT_CLASSPATH) uk.ac.starlink.xdoc.MultiXML \
             -style toHTML.xslt \
             -param JAVADOCS=../javadocs/ \
             -param VERSION=$(PKG_VERS) \
             -param COVERIMAGE=$(COVERIMAGE).png \
             -param CSS_HREF=$(STYLESHEET) \
             sun252.xml sun252
	cp $(COVERIMAGE).png $(STYLESHEET) sun252/

sun252.fo: sun252.xml docs.dtd $(HANDLER_DOCS) scheme-docs.xml \
           toFo.xslt $(COVERIMAGE).svg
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
        for package in cdf connect ecsv pds gbin feather fits mirage parquet \
                       table util votable; do \
           tar c -C $(STARJAVA_SRC)/$$package/src/main . | tar x; \
        done
	find stil_src -name .svn -type d -prune \
                      -exec rm -rf '{}' ';'
	find stil_src -type f \
                      -not \( -name '*.java' -o -name '*.html' \) \
                      -exec rm '{}' ';'
	cd stil_src; rm -r uk/ac/starlink/fits/FitsArrayBuilder.java \
                           uk/ac/starlink/fits/ReadableFitsArrayImpl.java \
                           uk/ac/starlink/fits/WritableFitsArrayImpl.java \
                           uk/ac/starlink/fits/FitsNdxHandler.java \
                           uk/ac/starlink/util/TestCase*
	find stil_src/uk/ac/starlink/util/gui/ \
             -type f \
             -not -name "DragListener.java" \
             -exec rm '{}' ';'

stil_src.zip: stil_src
	( cd stil_src; jar cM . ) > $@

stil.jar stil_jars.zip:
	java -classpath $(STARJAVA_LIB)/util/util.jar \
                        uk.ac.starlink.util.SuperJar \
            $(STARJAVA_LIB)/table/table.jar \
            $(STARJAVA_LIB)/feather/feather.jar \
            $(STARJAVA_LIB)/fits/fits.jar \
            $(STARJAVA_LIB)/votable/votable.jar \
            $(STARJAVA_LIB)/ecsv/ecsv.jar \
            $(STARJAVA_LIB)/pds/pds.jar \
            $(STARJAVA_LIB)/cdf/cdf.jar \
            $(STARJAVA_LIB)/parquet/parquet.jar \
            $(STARJAVA_LIB)/gbin/gbin.jar \
            $(STARJAVA_LIB)/connect/connect.jar \
            $(STARJAVA_LIB)/mirage/mirage.jar \
            -xjar junit.jar \
            -xjar hdx.jar \
            -xjar ndx.jar \
            -xjar jniast.jar \
            -xjar array.jar \
            -xjar parquet-mr-stil.jar \
            -oj stil.jar \
            -oz stil_jars.zip

javadocs: stil.jar stil_src
	rm -rf javadocs
	mkdir javadocs
	javadoc -d javadocs \
                -quiet \
                -windowtitle STIL \
                -doctitle "STIL<br>Starlink Tables Infrastructure Library" \
                -link http://docs.oracle.com/javase/8/docs/api \
                -source 1.8 \
                -Xdoclint:all,-missing \
                -overview stil_overview.html \
                -classpath stil.jar:$(STARJAVA)/lib/array/array.jar:$(STARJAVA)/lib/pal/pal.jar:$(STARJAVA)/lib/srb/srb.jar:$(STARJAVA)/lib/astrogrid/astrogrid.jar \
                -sourcepath stil_src \
                uk.ac.starlink.cdf \
                uk.ac.starlink.connect \
                uk.ac.starlink.ecsv \
                uk.ac.starlink.pds4 \
                uk.ac.starlink.feather \
                uk.ac.starlink.gbin \
                uk.ac.starlink.mirage \
                uk.ac.starlink.parquet \
                uk.ac.starlink.table \
                uk.ac.starlink.table.formats \
                uk.ac.starlink.table.gui \
                uk.ac.starlink.table.jdbc \
                uk.ac.starlink.table.storage \
                uk.ac.starlink.util \
                uk.ac.starlink.votable \
                uk.ac.starlink.votable.datalink \
                uk.ac.starlink.votable.dom \
                `ls $(STARJAVA_SRC)/fits/src/main/uk/ac/starlink/fits/*.java | egrep -v 'FitsArray|FitsNdx'` \
                $(STARJAVA_SRC)/util/src/main/uk/ac/starlink/util/gui/DragListener.java


javadocs.zip: javadocs
	jar cMf $@ javadocs

stil_doc.zip: index.html javadocs $(IMAGES) \
              sun252 sun252.html sun252.xml sun252.pdf $(STYLESHEET)
	jar cMf $@ index.html javadocs $(IMAGES) \
                   sun252 sun252.html sun252.xml sun252.pdf $(STYLESHEET)
           
$(CODE_TEST).java: toJava.xslt docs.dtd sun252.xml
	$(XSLTPROC) -param CLASSNAME $(CODE_TEST) \
                    toJava.xslt sun252.xml >$@

$(ARTIFACT_PKG).jar: stil.jar
	rm -rf tmp
	mkdir tmp
	cd tmp && \
	jar xf ../stil.jar uk/ac/starlink/ && \
	jar cf ../$@ uk
	rm -rf tmp


$(ARTIFACT_PKG)-sources.jar: stil_src.zip
	rm -rf tmp
	mkdir tmp
	cd tmp && \
	jar xf ../stil_src.zip && \
        rm -rf uk/ac/starlink/votable/soap && \
	jar cf ../$@ uk
	rm -rf tmp

$(ARTIFACT_PKG)-javadoc.jar: $(ARTIFACT_PKG)-sources.jar stil.jar
	rm -rf tmp
	mkdir tmp
	mkdir tmp/src tmp/jdoc
	cd tmp/src && jar xf ../../$(ARTIFACT_PKG)-sources.jar
	cp stil_overview.html tmp/jdoc/
	javadoc -d tmp/jdoc \
                -quiet \
                -windowtitle STIL \
                -source 1.8 \
                -Xdoclint:all,-missing \
                -overview stil_overview.html \
                -classpath stil.jar:$(STARJAVA)/lib/array/array.jar:$(STARJAVA)/lib/pal/pal.jar:$(STARJAVA)/lib/srb/srb.jar:$(STARJAVA)/lib/astrogrid/astrogrid.jar \
                -sourcepath tmp/src \
                uk.ac.starlink.cdf \
                uk.ac.starlink.connect \
                uk.ac.starlink.ecsv \
                uk.ac.starlink.pds4 \
                uk.ac.starlink.feather \
                uk.ac.starlink.gbin \
                uk.ac.starlink.mirage \
                uk.ac.starlink.parquet \
                uk.ac.starlink.table \
                uk.ac.starlink.table.formats \
                uk.ac.starlink.table.gui \
                uk.ac.starlink.table.jdbc \
                uk.ac.starlink.table.storage \
                uk.ac.starlink.util \
                uk.ac.starlink.votable \
                uk.ac.starlink.votable.datalink \
                uk.ac.starlink.votable.dom \
                && \
	jar cf $@ -C tmp/jdoc .
	rm -rf tmp

