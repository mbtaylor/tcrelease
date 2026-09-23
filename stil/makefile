#  Makefile for building the STIL web page

PKG_NAME = stil
# PKG_VERS has form N.N[-N], PKG_VERS_ has form N.N[.N]
PKG_VERS = 4.3-6+
PKG_VERS_ = 4.3.6+
PKG_DATE = "21 August 2026"
SETTINGS = /home/mbt/.m2/settings.xml

SONATYPE_NAMESPACE = uk/ac/starlink
ARTIFACT_PKG = stil-$(PKG_VERS_)
ARTIFACT_PATH = $(SONATYPE_NAMESPACE)/$(PKG_NAME)/$(PKG_VERS_)
ARTIFACTS = $(ARTIFACT_PKG).pom \
            $(ARTIFACT_PKG).jar \
            $(ARTIFACT_PKG)-sources.jar \
            $(ARTIFACT_PKG)-javadoc.jar

STARJAVA = ../starjava
STARJAVA_SRC = $(STARJAVA)/source
STARJAVA_LIB = $(STARJAVA)/lib
XDOC_LIB = $(STARJAVA)/lib/xdoc
XDOC_ETC = $(STARJAVA)/etc/xdoc
WWW_PAGES_DIR = pages
WWW_ARCHIVE_DIR = archive
WWW_ARCHIVE_SUBDIR = $(WWW_ARCHIVE_DIR)/v$(PKG_VERS)
WWW_ARCHIVE_FILES = stil.jar stil_jars.zip stil_doc.zip stil_src.zip
COVERIMAGE = stil_arch
STYLESHEET = sun-style.css
IMAGES = stil_large.png stil_small.png starlinklogo3.png $(COVERIMAGE).svg
XSLTPROC = java -classpath $(STARJAVA_LIB)/xdoc/xdoc.jar \
                           uk.ac.starlink.xdoc.XalanProc
CHECK_LINKS = java8 -classpath $(STARJAVA_LIB)/xdoc/xdoc.jar \
                               uk.ac.starlink.xdoc.LinkChecker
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

BUILT_FILES = sun252.zip javadocs.zip stil_doc.zip stil.jar stil_jars.zip \
              stil_src.zip sun252.html index.html sun252.pdf stil.version \
              $(ARTIFACTS)

XDOC_ETC_FILES = toHTML1.xslt toHTML.xslt toFo.xslt xhtml.xslt docs.dtd \
                 $(STYLESHEET)

TABLE_DOCS = fits-plus.xml fits-wide.xml

HANDLER_DOCS = in-ascii.xml \
               in-cdf.xml \
               in-colfits-basic.xml \
               in-csv.xml \
               in-ecsv.xml \
               in-pds4.xml \
               in-parquet.xml \
               in-hapi.xml \
               in-feather.xml \
               in-fits.xml \
               in-mrt.xml \
               in-gbin.xml \
               in-ipac.xml \
               in-tst.xml \
               in-votable.xml \
               in-ver.xml \
               in-wdc.xml \
               out-ascii.xml \
               out-csv.xml \
               out-fits.xml \
               out-ecsv.xml \
               out-parquet.xml \
               out-feather.xml \
               out-html.xml \
               out-ipac.xml \
               out-latex.xml \
               out-mirage.xml \
               out-text.xml \
               out-tst.xml \
               out-votable.xml \
               out-colfits.xml

$(HANDLER_DOCS): $(STILTS_JAR)
	java -Djava.awt.headless=true \
             -classpath $(STILTS_JAR) \
             uk.ac.starlink.ttools.build.HandlerDoc -files

scheme-docs.xml: $(STILTS_JAR)
	java -Djava.awt.headless=true \
             -classpath $(STILTS_JAR) \
             uk.ac.starlink.ttools.build.SchemeDoc -stil -nostilts \
             >$@

$(TABLE_DOCS):
	cp $(STARJAVA)/source/votable/src/docs/fits-plus.xml .
	cp $(STARJAVA)/source/fits/src/docs/fits-wide.xml .

$(XDOC_ETC_FILES): $(XDOC_ETC)/$@
	cp $(XDOC_ETC)/$@ .

build: $(BUILT_FILES) $(IMAGES)

$(WWW_PAGES_DIR): $(BUILT_FILES)
	rm -rf $(WWW_PAGES_DIR)
	mkdir -p $(WWW_PAGES_DIR)
	cp stil.jar stil_jars.zip stil_doc.zip stil_src.zip \
           $(WWW_PAGES_DIR)
	cd $(WWW_PAGES_DIR); jar xf stil_doc.zip

$(WWW_ARCHIVE_DIR): $(WWW_PAGES_DIR)
	rm -rf $(WWW_ARCHIVE_DIR)
	mkdir -p $(WWW_ARCHIVE_SUBDIR)
	for f in $(WWW_ARCHIVE_FILES); \
        do \
           cp $(WWW_PAGES_DIR)/$$f $(WWW_ARCHIVE_SUBDIR)/; \
        done

# Uploads a bundle of artifacts to the Sonatype central repository ready
# for publication.
# First you will be asked for GPG password (it's the same as andromeda login)
# Sonatype username is mbtaylor.
# See https://central.sonatype.org/publish/publish-portal-api/
uploadmaven: central-bundle.zip central-token
	curl --header "Authorization: Bearer `cat central-token`" \
             --form bundle=@central-bundle.zip \
             https://central.sonatype.com/api/v1/publisher/upload
	@echo
	@echo "Now go to https://central.sonatype.com/publishing/deployments"

# Construct a bearer token from the relevant username/password in the
# maven settings file.  It's a base64-encoded username:password string.
central-token: $(SETTINGS)
	touch $@
	chmod 600 $@
	( xmllint -xpath '//server[id="central"]/username/text()' $(SETTINGS); \
	  echo :; \
	  xmllint -xpath '//server[id="central"]/password/text()' $(SETTINGS) )\
        | tr -d '\n' \
        | base64 \
        > $@
 
# Construct an artifact bundle ready for upload to the Sonatype central
# repository.  It has to be in a constrained format.
# See https://central.sonatype.org/publish/publish-portal-upload/
central-bundle.zip: $(ARTIFACT_PKG).pom $(ARTIFACT_PKG).jar \
                    $(ARTIFACT_PKG)-sources.jar $(ARTIFACT_PKG)-javadoc.jar
	rm -rf tmp
	mkdir -p tmp/$(ARTIFACT_PATH)
	cd tmp
	cp $(ARTIFACT_PKG).pom $(ARTIFACT_PKG).jar \
           $(ARTIFACT_PKG)-sources.jar $(ARTIFACT_PKG)-javadoc.jar \
           tmp/$(ARTIFACT_PATH)/
	cd tmp/$(ARTIFACT_PATH); \
        for f in *.pom *.jar; do \
           gpg -ab $$f; \
           md5sum $$f | sed 's/ .*//' > $$f.md5; \
           sha1sum $$f | sed 's/ .*//' > $$f.sha1; \
        done
	jar cMf $@ -C tmp uk
	jar tf $@ | sort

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
	rm -rf javadocs sun252 stil_src tmp sun252.fo
	rm -rf $(WWW_PAGES_DIR) $(WWW_ARCHIVE_DIR)
	rm -f $(BUILT_FILES) $(HANDLER_DOCS) $(TABLE_DOCS) scheme-docs.xml
	rm -f $(XDOC_ETC_FILES)
	rm -f $(TEST_JAR)
	rm -f $(CODE_TEST).java
	rm -f central-bundle.zip central-token

stil.version: makefile
	echo $(PKG_VERS) > $@
	cp $@ $(STARJAVA_SRC)/table/src/resources/uk/ac/starlink/table/

index.html: stil.xhtml xhtml.xslt stil.version stil_src.zip stil.jar \
            stil_jars.zip
	$(XSLTPROC) -param VERSION $(PKG_VERS) \
                    -param DATE $(PKG_DATE) \
                    xhtml.xslt stil.xhtml >$@

sun252.html: sun252.xml docs.dtd $(HANDLER_DOCS) $(TABLE_DOCS) scheme-docs.xml \
             toHTML1.xslt $(COVERIMAGE).svg $(STYLESHEET)
	$(XSLTPROC) -param VERSION $(PKG_VERS) \
                    -param JAVADOCS javadocs/ \
                    -param COVERIMAGE $(COVERIMAGE).svg \
                    -param CSS_HREF $(STYLESHEET) \
                    toHTML1.xslt sun252.xml >$@

sun252: sun252.xml docs.dtd $(HANDLER_DOCS) $(TABLE_DOCS) scheme-docs.xml \
        toHTML.xslt toHTML1.xslt $(COVERIMAGE).svg $(STYLESHEET)
	rm -rf sun252
	java -classpath $(EXT_CLASSPATH) uk.ac.starlink.xdoc.MultiXML \
             -style toHTML.xslt \
             -param JAVADOCS=../javadocs/ \
             -param VERSION=$(PKG_VERS) \
             -param COVERIMAGE=$(COVERIMAGE).svg \
             -param CSS_HREF=$(STYLESHEET) \
             sun252.xml sun252
	cp $(COVERIMAGE).svg $(STYLESHEET) sun252/

sun252.fo: sun252.xml docs.dtd $(HANDLER_DOCS) $(TABLE_DOCS) scheme-docs.xml \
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
	starjava_src=`realpath $(STARJAVA_SRC)`; \
	cd stil_src; \
        for package in auth cdf connect ecsv feather fits gbin hapi \
                       mirage parquet pds table util votable; do \
           tar c -C $${starjava_src}/$${package}/src/main . | tar x; \
        done
	find stil_src -name .svn -type d -prune \
                      -exec rm -rf '{}' ';'
	find stil_src -type f \
                      -not \( -name '*.java' -o -name '*.html' \) \
                      -exec rm '{}' ';'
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
            $(STARJAVA_LIB)/hapi/hapi.jar \
            $(STARJAVA_LIB)/gbin/gbin.jar \
            $(STARJAVA_LIB)/connect/connect.jar \
            $(STARJAVA_LIB)/mirage/mirage.jar \
            -xent META-INF/maven/ \
            -xjar junit.jar \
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
                -classpath stil.jar:$(STARJAVA)/lib/pal/pal.jar:$(STARJAVA)/lib/srb/srb.jar:$(STARJAVA)/lib/astrogrid/astrogrid.jar \
                -sourcepath stil_src \
                uk.ac.starlink.auth \
                uk.ac.starlink.cdf \
                uk.ac.starlink.connect \
                uk.ac.starlink.ecsv \
                uk.ac.starlink.pds4 \
                uk.ac.starlink.feather \
                uk.ac.starlink.fits \
                uk.ac.starlink.gbin \
                uk.ac.starlink.hapi \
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

$(ARTIFACT_PKG).pom: pom.xml.in
	sed 's/PKG_VERSION/$(PKG_VERS_)/g' <$< >$@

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
                -classpath stil.jar:$(STARJAVA)/lib/pal/pal.jar:$(STARJAVA)/lib/srb/srb.jar:$(STARJAVA)/lib/astrogrid/astrogrid.jar \
                -sourcepath tmp/src \
                uk.ac.starlink.auth \
                uk.ac.starlink.cdf \
                uk.ac.starlink.connect \
                uk.ac.starlink.ecsv \
                uk.ac.starlink.pds4 \
                uk.ac.starlink.feather \
                uk.ac.starlink.fits \
                uk.ac.starlink.gbin \
                uk.ac.starlink.hapi \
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

