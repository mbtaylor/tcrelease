# tcrelease

This contains the machinery required to build and package
TOPCAT, STILTS and STIL for release.
It does the [starjava](https://github.com/Starlink/starjava) build
in a submodule, then applies additional packaging and generates
web pages suitable for uploading.
These end up as the package web pages currently hosted at

* http://www.starlink.ac.uk/stil/
* http://www.starlink.ac.uk/stilts/
* http://www.starlink.ac.uk/topcat/

## Build procedure

In principle, you can just write `make build` at the top level.
However, this probably doesn't work.

The problem is that the DMG file has to be built on a Mac,
but the java compilation (hence jar files) have to be built
using a Java 8 JDK, and there doesn't appear to be a good and
up to date Java 8 JDK that runs nicely on Mac.
The DMG build depends on topcat-extra.jar, and the topcat build
depends on the DMG file.

Here is what I currently do.
* Do the starjava build on Linux:
  * `make build-starjava`
* Do the DMG build on Mac:
   * copy `starjava/lib/topcat/topcat-extra.jar` just built on Linux
     to the `dmg` directory on Mac
   * `make build-dmg`
* Copy `dmg/topcat-all.dmg` just built on Mac to the `dmg` directory on Linux
* Continue with the rest of the build on Linux:
  * `make build`

If it becomes possible to build the whole thing on one platform
then this can get much simpler.


