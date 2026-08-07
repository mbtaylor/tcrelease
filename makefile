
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

ANT = $(STARJAVA)/source/ant/bin/ant -Djava.awt.headless=true
ANT_TOP = $(ANT) -f $(STARJAVA)/source/build.xml
ANT_STILTS = $(ANT) -f $(STARJAVA)/source/ttools/build.xml
ANT_TOPCAT = $(ANT) -f $(STARJAVA)/source/topcat/build.xml
RSYNC = rsync -aL --delete --info=COPY,DEL,NAME


# Local
# PAGES_DIR = /home/mbt/public_html/
# ARCHIVE_DIR = /mbt/user/www/htdocs/releases

PAGES_DIR = /mbt/scratch/release/pages
ARCHIVE_DIR = /mbt/scratch/release/archive

build: build-starjava
	cd stil; make build
	cd stilts; make build
	cd topcat; make build

test: build-starjava
	cd stil; make test
	cd stilts; make test
	cd topcat; make test

stage:
	cd stil; make pages archive
	cd stilts; make pages archive
	cd topcat; make pages archive
	rm -rf www/pages www/archive
	for p in stil stilts topcat; \
	do \
           mkdir -p www/pages/$$p www/archive/$$p; \
	   cp -a $$p/pages/* www/pages/$$p/; \
	   cp -a $$p/archive/* www/archive/$$p/; \
	done

unstage:
	rm -rf www/pages www/archive

deploy-pages: stage $(PAGES_DIR)/stil $(PAGES_DIR)/stilts $(PAGES_DIR)/topcat
	$(RSYNC) www/pages/stil $(PAGES_DIR)/
	$(RSYNC) www/pages/stilts $(PAGES_DIR)/
	$(RSYNC) www/pages/topcat $(PAGES_DIR)/

# Deliberately fails if the versioned target directory already exists.
# If you want to overwrite, it delete the target first.
deploy-archive: stage $(ARCHIVE_DIR)
	for p in stil stilts topcat; \
        do \
	   subdir=`cd www/archive/$$p && ls -1 | head -1`; \
	   mkdir $(ARCHIVE_DIR)/$$p/$$subdir && \
           echo "copy files to $(ARCHIVE_DIR)/$$p/$$subdir" && \
           cp -r www/archive/$$p/$$subdir/* $(ARCHIVE_DIR)/$$p/$$subdir/; \
        done

clean: 
	rm -rf www/pages www/archive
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

# Note: the docs-pdf builds here are problematic; they cannot be done headless
# (the forked Fop runs fail both with and without -Djava.awt.headless=true).
# The PDF build is also very slow for reasons I don't understand well.
# Since nobody reads the PDFs the docs-pdf targets could just be dispensed with.
$(STARJAVA_BUILT_FILES):
	$(ANT_TOP) deinstall clean build install export-full-built test
	$(ANT_STILTS) docs-pdf build-standalone install
	$(ANT_TOPCAT) docs-pdf build-standalone install

