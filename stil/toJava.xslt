<?xml version="1.0"?>
<xsl:stylesheet version="1.0"
                xmlns:xsl="http://www.w3.org/1999/XSL/Transform">

  <xsl:param name="CLASSNAME" select="CodeTest"/>

  <xsl:output method="text"/>

  <xsl:template match="sun">
    <xsl:apply-templates select="descendant::blockcode/imports"/>

import junit.framework.TestCase;
import junit.framework.TestSuite;
import junit.textui.TestRunner;

public class <xsl:value-of select="$CLASSNAME"/> extends TestCase {

    public <xsl:value-of select="$CLASSNAME"/>( String name ) {
        super( name );
    }

    <xsl:apply-templates select="descendant::blockcode"/>

    public static TestSuite suite() {
        return new TestSuite( <xsl:value-of select="$CLASSNAME"/>.class );
    }

    public static void main( String[] args ) {
        TestRunner.run( suite() );
    }
}

  </xsl:template>

  <xsl:template match="blockcode">
    <xsl:apply-templates select="text()|hidden"/>
  </xsl:template>

</xsl:stylesheet>
