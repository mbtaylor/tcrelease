<?xml version="1.0"?>
<xsl:stylesheet version="1.0"
                xmlns:xsl="http://www.w3.org/1999/XSL/Transform">

  <xsl:output method="html"
              doctype-public="-//W3C//DTD HTML 4.0//EN"/>

  <xsl:template match="html">
    <xsl:copy-of select="."/>
  </xsl:template>

</xsl:stylesheet>
