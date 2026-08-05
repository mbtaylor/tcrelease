
STARJAVA = ./starjava

STARJAVA_BUILT_FILES = \
        $(STARJAVA)/bin/stilts \
        $(STARJAVA)/bin/topcat \
        $(STARJAVA)/docs/ttools/sun256.pdf \
        $(STARJAVA)/docs/topcat/sun253.pdf \
        $(STARJAVA)/lib/ttools/stilts-app.jar \
        $(STARJAVA)/lib/ttools/stilts.jar \
        $(STARJAVA)/lib/topcat/topcat-full.jar \
        $(STARJAVA)/lib/topcat/topcat-extra.jar \
        $(STARJAVA)/source/starjava.zip \

ANT = $(STARJAVA)/source/ant/bin/ant
ANT_TOP = $(ANT) -f $(STARJAVA)/source/build.xml
ANT_STILTS = $(ANT) -f $(STARJAVA)/source/ttools/build.xml
ANT_TOPCAT = $(ANT) -f $(STARJAVA)/source/topcat/build.xml

WWW_DIR = /home/mbt/public_html

build: build-starjava
	cd stil; make build
	cd stilts; make build
	cd topcat; make build

test: build-starjava
	cd stil; make test
	cd stilts; make test
	cd topcat; make test

stage-www:
	cd stil; make www
	cd stilts; make www
	cd topcat; make www

install-www:
	for p in stil stilts topcat; \
        do \
           rm -rf $(WWW_DIR)/$$p; \
           cp www/$$p/* $(WWW_DIR)/; \
        done

clean: 
	rm -rf www
	cd stil; make clean
	cd stilts; make clean
	cd topcat; make clean

veryclean: clean clean-starjava

build-starjava: $(STARJAVA_BUILT_FILES)

build-dmg:
	cd dmg; make dmg

clean-starjava:
	cd starjava/source
	$(ANT) -f $(STARJAVA)/source/build.xml deinstall clean

$(STARJAVA_BUILT_FILES):
	$(ANT_TOP) deinstall clean build install export-full-built test
	$(ANT_STILTS) docs-pdf build-standalone install
	$(ANT_TOPCAT) docs-pdf build-standalone install

